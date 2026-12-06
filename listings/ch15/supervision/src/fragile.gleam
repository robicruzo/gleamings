//// A worker that crashes when given bad input.

import gleam/erlang/process.{type Name, type Subject}
import gleam/int
import gleam/otp/actor
import gleam/otp/supervision

// ANCHOR: worker
pub type Message {
  Divide(divisor: Int, reply_to: Subject(Int))
  Handled(reply_to: Subject(Int))
}

/// The state is how many messages this incarnation has handled.
fn handle_message(handled: Int, message: Message) -> actor.Next(Int, Message) {
  case message {
    Divide(divisor:, reply_to:) -> {
      let assert Ok(answer) = int.divide(100, divisor)
        as "the divisor must not be zero"
      process.send(reply_to, answer)
      actor.continue(handled + 1)
    }
    Handled(reply_to:) -> {
      process.send(reply_to, handled)
      actor.continue(handled + 1)
    }
  }
}

pub fn start(name: Name(Message)) -> actor.StartResult(Subject(Message)) {
  actor.new(0)
  |> actor.named(name)
  |> actor.on_message(handle_message)
  |> actor.start
}

pub fn supervised(
  name: Name(Message),
) -> supervision.ChildSpecification(Subject(Message)) {
  supervision.worker(fn() { start(name) })
}

// ANCHOR_END: worker

// ANCHOR: api
pub fn divide(worker: Subject(Message), divisor: Int) -> Int {
  actor.call(worker, waiting: 1000, sending: Divide(divisor, _))
}

/// Like `divide`, but doesn't wait for (or need) a reply.
pub fn divide_and_forget(worker: Subject(Message), divisor: Int) -> Nil {
  actor.send(worker, Divide(divisor, process.new_subject()))
}

pub fn handled(worker: Subject(Message)) -> Int {
  actor.call(worker, waiting: 1000, sending: Handled)
}
// ANCHOR_END: api
