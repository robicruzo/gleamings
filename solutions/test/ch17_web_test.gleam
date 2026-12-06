import ch17_web.{Task} as ex
import gleam/http
import gleam/json
import wisp/simulate

pub fn ex01_health_test() {
  let response = ex.health(simulate.request(http.Get, "/health"))
  assert response.status == 200
  assert simulate.read_body(response) == "{\"status\":\"ok\"}"
  assert ex.health(simulate.request(http.Post, "/health")).status == 405
}

pub fn ex02_greet_test() {
  let response = ex.greet(simulate.request(http.Get, "/greet?name=Ada"))
  assert response.status == 200
  assert simulate.read_body(response) == "Hello, Ada!"
  assert ex.greet(simulate.request(http.Get, "/greet")).status == 400
}

pub fn ex03_task_decoder_test() {
  let parse = fn(text) { json.parse(text, ex.task_decoder()) }
  assert parse("{\"title\": \"write\", \"done\": true}")
    == Ok(Task("write", True))
  assert parse("{\"title\": \"read\"}") == Ok(Task("read", False))
  let assert Error(_) = parse("{\"done\": true}")
}

pub fn ex04_task_to_json_test() {
  assert json.to_string(ex.task_to_json(Task("write", False)))
    == "{\"title\":\"write\",\"done\":false}"
}

pub fn ex05_router_test() {
  let home = ex.router(simulate.request(http.Get, "/"))
  assert home.status == 200
  assert simulate.read_body(home) == "home"

  let task = ex.router(simulate.request(http.Get, "/tasks/42"))
  assert task.status == 200
  assert simulate.read_body(task) == "{\"id\":42}"
  assert ex.router(simulate.request(http.Get, "/tasks/abc")).status == 400

  let created =
    simulate.request(http.Post, "/tasks")
    |> simulate.json_body(json.object([#("title", json.string("ship it"))]))
    |> ex.router
  assert created.status == 201
  assert simulate.read_body(created) == "{\"title\":\"ship it\",\"done\":false}"

  let invalid =
    simulate.request(http.Post, "/tasks")
    |> simulate.json_body(json.object([#("name", json.string("x"))]))
    |> ex.router
  assert invalid.status == 422

  assert ex.router(simulate.request(http.Get, "/nope")).status == 404
}
