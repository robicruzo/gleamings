//// The link store: an actor that owns every short link, and saves them to
//// disk so they survive crashes and restarts.

import gleam/dict.{type Dict}
import gleam/erlang/process.{type Name, type Subject}
import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/otp/actor
import gleam/otp/supervision
import gleam/result
import gleam/string
import simplifile

// ANCHOR: types
pub type Link {
  Link(slug: String, url: String, visits: Int)
}

pub type CreateError {
  InvalidUrl
  InvalidSlug
  SlugTaken
}

/// A handle for talking to the store. It wraps a *named* subject, so it keeps
/// working after the store is restarted by its supervisor.
pub opaque type Links {
  Links(subject: Subject(Message))
}

pub opaque type Message {
  Create(
    url: String,
    slug: Option(String),
    reply_to: Subject(Result(Link, CreateError)),
  )
  Lookup(slug: String, reply_to: Subject(Result(Link, Nil)))
  Visit(slug: String, reply_to: Subject(Result(String, Nil)))
  Delete(slug: String, reply_to: Subject(Bool))
  All(reply_to: Subject(List(Link)))
}

type State {
  State(path: String, links: Dict(String, Link), next_id: Int)
}

// ANCHOR_END: types

// ANCHOR: start
pub fn supervised(
  name: Name(Message),
  path: String,
) -> supervision.ChildSpecification(Subject(Message)) {
  supervision.worker(fn() { start(name, path) })
}

pub fn start(
  name: Name(Message),
  path: String,
) -> actor.StartResult(Subject(Message)) {
  actor.new_with_initialiser(1000, fn(self) {
    let links = load(path)
    State(path:, links:, next_id: dict.size(links) + 1)
    |> actor.initialised
    |> actor.returning(self)
    |> Ok
  })
  |> actor.named(name)
  |> actor.on_message(handle_message)
  |> actor.start
}

pub fn from_name(name: Name(Message)) -> Links {
  Links(process.named_subject(name))
}

// ANCHOR_END: start

// ANCHOR: handle
fn handle_message(
  state: State,
  message: Message,
) -> actor.Next(State, Message) {
  case message {
    Create(url:, slug:, reply_to:) ->
      case create(state, url, slug) {
        Ok(#(link, state)) -> {
          save(state)
          process.send(reply_to, Ok(link))
          actor.continue(state)
        }
        Error(error) -> {
          process.send(reply_to, Error(error))
          actor.continue(state)
        }
      }

    Lookup(slug:, reply_to:) -> {
      process.send(reply_to, dict.get(state.links, slug))
      actor.continue(state)
    }

    Visit(slug:, reply_to:) ->
      case dict.get(state.links, slug) {
        Ok(link) -> {
          let link = Link(..link, visits: link.visits + 1)
          let state =
            State(..state, links: dict.insert(state.links, slug, link))
          save(state)
          process.send(reply_to, Ok(link.url))
          actor.continue(state)
        }
        Error(Nil) -> {
          process.send(reply_to, Error(Nil))
          actor.continue(state)
        }
      }

    Delete(slug:, reply_to:) -> {
      let existed = dict.has_key(state.links, slug)
      let state = State(..state, links: dict.delete(state.links, slug))
      save(state)
      process.send(reply_to, existed)
      actor.continue(state)
    }

    All(reply_to:) -> {
      dict.values(state.links)
      |> list.sort(fn(a, b) { string.compare(a.slug, b.slug) })
      |> process.send(reply_to, _)
      actor.continue(state)
    }
  }
}

// ANCHOR_END: handle

// ANCHOR: create
fn create(
  state: State,
  url: String,
  slug: Option(String),
) -> Result(#(Link, State), CreateError) {
  use url <- result.try(validate_url(url))
  use #(slug, next_id) <- result.try(case slug {
    Some(slug) -> {
      use slug <- result.try(validate_slug(slug))
      case dict.has_key(state.links, slug) {
        True -> Error(SlugTaken)
        False -> Ok(#(slug, state.next_id))
      }
    }
    None -> Ok(fresh_slug(state.links, state.next_id))
  })
  let link = Link(slug:, url:, visits: 0)
  let links = dict.insert(state.links, slug, link)
  Ok(#(link, State(..state, links:, next_id:)))
}

fn validate_url(url: String) -> Result(String, CreateError) {
  case string.trim(url) {
    "https://" <> rest | "http://" <> rest if rest != "" -> Ok(string.trim(url))
    _ -> Error(InvalidUrl)
  }
}

fn validate_slug(slug: String) -> Result(String, CreateError) {
  let allowed = "abcdefghijklmnopqrstuvwxyz0123456789-"
  let length = string.length(slug)
  let valid_chars =
    string.to_graphemes(slug) |> list.all(string.contains(allowed, _))
  case length >= 1 && length <= 32 && valid_chars {
    True -> Ok(slug)
    False -> Error(InvalidSlug)
  }
}

/// Generated slugs are the next number in base 36: "1", "2", ... "a", ...
/// Skip any that someone has already claimed as a custom slug.
fn fresh_slug(links: Dict(String, Link), id: Int) -> #(String, Int) {
  let slug = string.lowercase(int.to_base36(id))
  case dict.has_key(links, slug) {
    True -> fresh_slug(links, id + 1)
    False -> #(slug, id + 1)
  }
}

// ANCHOR_END: create

// ANCHOR: persistence
/// One link per line: slug, visits and URL, separated by tabs.
fn save(state: State) -> Nil {
  let contents =
    dict.values(state.links)
    |> list.map(fn(link) {
      link.slug <> "\t" <> int.to_string(link.visits) <> "\t" <> link.url
    })
    |> string.join("\n")
  let assert Ok(Nil) = simplifile.write(to: state.path, contents:)
    as "the link store must be able to save its data"
  Nil
}

fn load(path: String) -> Dict(String, Link) {
  case simplifile.read(path) {
    Error(_) -> dict.new()
    Ok(contents) ->
      contents
      |> string.split("\n")
      |> list.filter_map(fn(line) {
        case string.split(line, "\t") {
          [slug, visits, url] -> {
            use visits <- result.map(int.parse(visits))
            #(slug, Link(slug:, url:, visits:))
          }
          _ -> Error(Nil)
        }
      })
      |> dict.from_list
  }
}

// ANCHOR_END: persistence

// ANCHOR: api
pub fn create_link(
  links: Links,
  url: String,
  slug: Option(String),
) -> Result(Link, CreateError) {
  actor.call(links.subject, waiting: 1000, sending: Create(url, slug, _))
}

pub fn lookup(links: Links, slug: String) -> Result(Link, Nil) {
  actor.call(links.subject, waiting: 1000, sending: Lookup(slug, _))
}

pub fn visit(links: Links, slug: String) -> Result(String, Nil) {
  actor.call(links.subject, waiting: 1000, sending: Visit(slug, _))
}

pub fn delete(links: Links, slug: String) -> Bool {
  actor.call(links.subject, waiting: 1000, sending: Delete(slug, _))
}

pub fn all(links: Links) -> List(Link) {
  actor.call(links.subject, waiting: 1000, sending: All)
}
// ANCHOR_END: api
