// ANCHOR: all
import gleam/erlang/process.{type Subject}
import gleam/otp/actor
import gleam/result

pub type Message {
  Increment(by: Int)
  Get(reply_to: Subject(Int))
}

pub fn start() -> Result(Subject(Message), actor.StartError) {
  actor.new(0)
  |> actor.on_message(handle_message)
  |> actor.start
  |> result.map(fn(started) { started.data })
}

fn handle_message(count: Int, message: Message) -> actor.Next(Int, Message) {
  case message {
    Increment(by:) -> actor.continue(count + by)
    Get(reply_to:) -> {
      process.send(reply_to, count)
      actor.continue(count)
    }
  }
}

pub fn increment(counter: Subject(Message), by amount: Int) -> Nil {
  actor.send(counter, Increment(by: amount))
}

pub fn get(counter: Subject(Message)) -> Int {
  actor.call(counter, waiting: 1000, sending: Get)
}
// ANCHOR_END: all
