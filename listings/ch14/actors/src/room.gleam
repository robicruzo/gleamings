//// A chat room: an actor that broadcasts every message to its members.

import gleam/erlang/process.{type Subject}
import gleam/list
import gleam/otp/actor
import gleam/result

// ANCHOR: room
pub type Message {
  Join(name: String, inbox: Subject(String))
  Leave(name: String)
  Say(name: String, text: String)
}

type Member {
  Member(name: String, inbox: Subject(String))
}

pub fn start() -> Result(Subject(Message), actor.StartError) {
  actor.new([])
  |> actor.on_message(handle_message)
  |> actor.start
  |> result.map(fn(started) { started.data })
}

fn handle_message(
  members: List(Member),
  message: Message,
) -> actor.Next(List(Member), Message) {
  case message {
    Join(name:, inbox:) -> {
      broadcast(members, name <> " joined")
      actor.continue([Member(name:, inbox:), ..members])
    }
    Leave(name:) -> {
      let members = list.filter(members, fn(m) { m.name != name })
      broadcast(members, name <> " left")
      actor.continue(members)
    }
    Say(name:, text:) -> {
      broadcast(members, name <> ": " <> text)
      actor.continue(members)
    }
  }
}

fn broadcast(members: List(Member), text: String) -> Nil {
  list.each(members, fn(member) { process.send(member.inbox, text) })
}
// ANCHOR_END: room
