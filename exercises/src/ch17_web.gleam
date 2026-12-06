//// Chapter 17 exercises: a tiny web API
////
//// These are request handlers in the style of Chapter 17. The tests call
//// them with fake requests from `wisp/simulate`, so no server is needed.

import gleam/dynamic/decode
import gleam/http.{Get, Post}
import gleam/int
import gleam/json.{type Json}
import gleam/list
import wisp.{type Request, type Response}

/// Exercise 17.1
/// GET /health returns status 200 with the JSON body {"status":"ok"}.
/// Any other method returns 405 Method Not Allowed.
///
/// Hint: `wisp.require_method(request, Get)` with `use`, then
/// `wisp.json_response`.
///
pub fn health(request: Request) -> Response {
  todo as "17.1: use <- wisp.require_method(request, Get); json_response"
}

/// Exercise 17.2
/// GET /greet?name=Ada returns 200 with the plain-text body "Hello, Ada!".
/// If there is no `name` query parameter, return 400 Bad Request (use
/// `wisp.bad_request("missing name")`).
///
/// Hint: `wisp.get_query(request)` gives a List(#(String, String)), and
/// `list.key_find` looks a key up in it.
///
pub fn greet(request: Request) -> Response {
  todo as "17.2: list.key_find(wisp.get_query(request), \"name\")"
}

pub type Task {
  Task(title: String, done: Bool)
}

/// Exercise 17.3
/// A decoder for a task: {"title": "...", "done": true}. The "done" field
/// is optional and defaults to False.
///
pub fn task_decoder() -> decode.Decoder(Task) {
  todo as "17.3: decode.field for title, decode.optional_field for done"
}

/// Exercise 17.4
/// Encode a task as JSON: {"title": "...", "done": false}
///
pub fn task_to_json(task: Task) -> Json {
  todo as "17.4: json.object with json.string and json.bool"
}

/// Exercise 17.5
/// A small router:
///   GET  /              -> 200, body "home"
///   GET  /tasks/<id>    -> 200 JSON {"id": <id>} when <id> is a number,
///                          400 Bad Request when it isn't
///   POST /tasks         -> decode the JSON body with `task_decoder`;
///                          201 with the task as JSON, or 422 if it doesn't decode
///   anything else       -> 404 Not Found
///
/// Hint: `case request.method, wisp.path_segments(request) { ... }`, and
/// `wisp.require_json` for the POST body.
///
pub fn router(request: Request) -> Response {
  todo as "17.5: match on #(method, segments) as in Listing 17-4"
}
