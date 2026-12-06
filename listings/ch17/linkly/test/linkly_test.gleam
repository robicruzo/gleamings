import gleam/erlang/process
import gleam/http
import gleam/http/response
import gleam/json
import gleam/option.{None, Some}
import gleam/otp/static_supervisor as supervisor
import gleeunit
import linkly/limiter
import linkly/links
import linkly/web
import wisp
import wisp/simulate

pub fn main() -> Nil {
  gleeunit.main()
}

// ANCHOR: setup
fn test_context(limit: Int) -> web.Context {
  let links_name = process.new_name("test_links")
  let path = "build/test-" <> wisp.random_string(12) <> ".db"
  let limiter_names = limiter.new_names()
  let assert Ok(_) =
    supervisor.new(supervisor.OneForOne)
    |> supervisor.add(links.supervised(links_name, path))
    |> supervisor.add(limiter.supervised(limiter_names, limit:, per: 1000))
    |> supervisor.start
  web.Context(
    links: links.from_name(links_name),
    limiter: limiter.from_names(limiter_names),
  )
}

// ANCHOR_END: setup

// ANCHOR: create_test
pub fn create_and_follow_test() {
  let context = test_context(100)

  let response =
    simulate.request(http.Post, "/links")
    |> simulate.json_body(
      json.object([#("url", json.string("https://gleam.run"))]),
    )
    |> web.handle_request(context)
  assert response.status == 201
  assert simulate.read_body(response)
    == "{\"slug\":\"1\",\"url\":\"https://gleam.run\",\"visits\":0}"

  let response = simulate.request(http.Get, "/1") |> web.handle_request(context)
  assert response.status == 303
  assert response.get_header(response, "location") == Ok("https://gleam.run")

  let response =
    simulate.request(http.Get, "/links/1") |> web.handle_request(context)
  assert simulate.read_body(response)
    == "{\"slug\":\"1\",\"url\":\"https://gleam.run\",\"visits\":1}"
}

// ANCHOR_END: create_test

pub fn custom_slug_test() {
  let context = test_context(100)
  let create = fn(slug) {
    simulate.request(http.Post, "/links")
    |> simulate.json_body(
      json.object([
        #("url", json.string("https://example.com")),
        #("slug", json.string(slug)),
      ]),
    )
    |> web.handle_request(context)
  }
  assert create("docs").status == 201
  assert create("docs").status == 409
  assert create("Not Allowed!").status == 422
}

pub fn validation_test() {
  let context = test_context(100)
  let response =
    simulate.request(http.Post, "/links")
    |> simulate.json_body(json.object([#("url", json.string("ftp://nope"))]))
    |> web.handle_request(context)
  assert response.status == 422
  assert simulate.read_body(response) == "{\"error\":\"invalid url\"}"

  let response =
    simulate.request(http.Post, "/links")
    |> simulate.json_body(json.object([#("link", json.string("x"))]))
    |> web.handle_request(context)
  assert response.status == 400

  let response =
    simulate.request(http.Post, "/links")
    |> simulate.string_body("not json")
    |> web.handle_request(context)
  assert response.status == 415
}

pub fn list_and_delete_test() {
  let context = test_context(100)
  let assert Ok(_) =
    links.create_link(context.links, "https://a.example", Some("a"))
  let assert Ok(_) = links.create_link(context.links, "https://b.example", None)

  let response =
    simulate.request(http.Get, "/links") |> web.handle_request(context)
  assert simulate.read_body(response)
    == "{\"links\":[{\"slug\":\"1\",\"url\":\"https://b.example\",\"visits\":0},{\"slug\":\"a\",\"url\":\"https://a.example\",\"visits\":0}]}"

  let delete = fn() {
    simulate.request(http.Delete, "/links/a") |> web.handle_request(context)
  }
  assert delete().status == 204
  assert delete().status == 404
  assert { simulate.request(http.Get, "/a") |> web.handle_request(context) }.status
    == 404
  assert { simulate.request(http.Put, "/links") |> web.handle_request(context) }.status
    == 405
}

// ANCHOR: rate_limit_test
pub fn rate_limit_test() {
  let context = test_context(3)
  let request_as = fn(client) {
    simulate.request(http.Get, "/")
    |> simulate.header("x-client-id", client)
    |> web.handle_request(context)
  }
  assert request_as("ana").status == 200
  assert request_as("ana").status == 200
  assert request_as("ana").status == 200
  assert request_as("ana").status == 429
  assert request_as("ben").status == 200
}

// ANCHOR_END: rate_limit_test

// ANCHOR: survives_crash_test
pub fn store_survives_a_crash_test() {
  let name = process.new_name("crash_test_links")
  let path = "build/test-" <> wisp.random_string(12) <> ".db"
  let assert Ok(_) =
    supervisor.new(supervisor.OneForOne)
    |> supervisor.add(links.supervised(name, path))
    |> supervisor.start
  let store = links.from_name(name)

  let assert Ok(_) = links.create_link(store, "https://gleam.run", Some("g"))
  let assert Ok(_) = links.visit(store, "g")

  // Kill the store process outright. The supervisor starts a new one,
  // which reloads everything from disk.
  let assert Ok(pid) = process.named(name)
  process.kill(pid)
  process.sleep(50)

  let assert Ok(new_pid) = process.named(name)
  assert new_pid != pid
  assert links.lookup(store, "g")
    == Ok(links.Link(slug: "g", url: "https://gleam.run", visits: 1))
}

// ANCHOR_END: survives_crash_test

pub fn idle_buckets_are_cleaned_up_test() {
  let names = limiter.new_names()
  let assert Ok(_) =
    supervisor.new(supervisor.OneForOne)
    |> supervisor.add(limiter.supervised(names, limit: 1, per: 20))
    |> supervisor.start
  let limiter = limiter.from_names(names)
  assert limiter.allow(limiter, "ana")
  assert !limiter.allow(limiter, "ana")
  process.sleep(100)
  assert limiter.allow(limiter, "ana")
}
