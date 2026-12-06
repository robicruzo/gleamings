//// HTTP: routing requests to the link store.

import gleam/dynamic/decode
import gleam/http.{Delete, Get, Post}
import gleam/http/request
import gleam/json
import linkly/codec
import linkly/limiter.{type Limiter}
import linkly/links.{type Links}
import wisp.{type Request, type Response}

// ANCHOR: context
pub type Context {
  Context(links: Links, limiter: Limiter)
}

// ANCHOR_END: context

// ANCHOR: handle_request
pub fn handle_request(request: Request, context: Context) -> Response {
  use <- wisp.log_request(request)
  use <- wisp.rescue_crashes
  use request <- wisp.handle_head(request)
  use <- rate_limit(request, context)

  case request.method, wisp.path_segments(request) {
    Get, [] -> wisp.ok() |> wisp.string_body("linkly is running\n")
    Get, ["links"] -> list_links(context)
    Post, ["links"] -> create_link(request, context)
    Get, ["links", slug] -> show_link(context, slug)
    Delete, ["links", slug] -> delete_link(context, slug)
    Get, [slug] -> follow(context, slug)
    _, ["links"] -> wisp.method_not_allowed([Get, Post])
    _, ["links", _] -> wisp.method_not_allowed([Get, Delete])
    _, _ -> wisp.not_found()
  }
}

// ANCHOR_END: handle_request

// ANCHOR: rate_limit
fn rate_limit(
  request: Request,
  context: Context,
  next: fn() -> Response,
) -> Response {
  let client = case request.get_header(request, "x-client-id") {
    Ok(id) -> id
    Error(Nil) -> "anonymous"
  }
  case limiter.allow(context.limiter, client) {
    True -> next()
    False -> wisp.json_response(codec.error_json("slow down"), 429)
  }
}

// ANCHOR_END: rate_limit

// ANCHOR: handlers
fn list_links(context: Context) -> Response {
  links.all(context.links)
  |> codec.links_to_json
  |> json.to_string
  |> wisp.json_response(200)
}

fn create_link(request: Request, context: Context) -> Response {
  use body <- wisp.require_json(request)
  case decode.run(body, codec.new_link_decoder()) {
    Error(_) ->
      wisp.json_response(codec.error_json("expected {\"url\": ...}"), 400)
    Ok(new) ->
      case links.create_link(context.links, new.url, new.slug) {
        Ok(link) ->
          wisp.json_response(json.to_string(codec.link_to_json(link)), 201)
        Error(links.InvalidUrl) ->
          wisp.json_response(codec.error_json("invalid url"), 422)
        Error(links.InvalidSlug) ->
          wisp.json_response(codec.error_json("invalid slug"), 422)
        Error(links.SlugTaken) ->
          wisp.json_response(codec.error_json("slug already taken"), 409)
      }
  }
}

fn show_link(context: Context, slug: String) -> Response {
  case links.lookup(context.links, slug) {
    Ok(link) ->
      wisp.json_response(json.to_string(codec.link_to_json(link)), 200)
    Error(Nil) -> wisp.json_response(codec.error_json("no such link"), 404)
  }
}

fn delete_link(context: Context, slug: String) -> Response {
  case links.delete(context.links, slug) {
    True -> wisp.no_content()
    False -> wisp.json_response(codec.error_json("no such link"), 404)
  }
}

fn follow(context: Context, slug: String) -> Response {
  case links.visit(context.links, slug) {
    Ok(url) -> wisp.redirect(to: url)
    Error(Nil) -> wisp.not_found()
  }
}
// ANCHOR_END: handlers
