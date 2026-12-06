//// One actor per user, started on demand under a factory supervisor.

import gleam/erlang/process.{type Subject}
import gleam/otp/actor
import gleam/otp/factory_supervisor as factory

// ANCHOR: sessions
pub type Message {
  Visit(page: String)
  History(reply_to: Subject(List(String)))
}

fn start_session(user: String) -> actor.StartResult(Subject(Message)) {
  actor.new([])
  |> actor.on_message(fn(pages, message) {
    case message {
      Visit(page:) -> actor.continue([page, ..pages])
      History(reply_to:) -> {
        process.send(reply_to, [user <> " visited:", ..pages])
        actor.continue(pages)
      }
    }
  })
  |> actor.start
}

pub fn start_factory() -> actor.StartResult(
  factory.Supervisor(String, Subject(Message)),
) {
  factory.worker_child(start_session)
  |> factory.start
}

pub fn open(
  sessions: factory.Supervisor(String, Subject(Message)),
  user: String,
) -> Result(Subject(Message), actor.StartError) {
  case factory.start_child(sessions, user) {
    Ok(started) -> Ok(started.data)
    Error(error) -> Error(error)
  }
}
// ANCHOR_END: sessions
