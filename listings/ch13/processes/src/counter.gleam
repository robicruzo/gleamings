//// A stateful process written by hand. Chapter 14 replaces all of this
//// plumbing with an actor.

import gleam/erlang/process.{type Subject}

// ANCHOR: messages
pub type Message {
  Increment(by: Int)
  Get(reply_to: Subject(Int))
  Stop
}

// ANCHOR_END: messages

// ANCHOR: start
pub fn start() -> Subject(Message) {
  let handshake = process.new_subject()

  process.spawn(fn() {
    let inbox = process.new_subject()
    process.send(handshake, inbox)
    loop(inbox, 0)
  })

  let assert Ok(inbox) = process.receive(handshake, within: 1000)
    as "the counter process should start immediately"
  inbox
}

fn loop(inbox: Subject(Message), count: Int) -> Nil {
  case process.receive_forever(inbox) {
    Increment(by:) -> loop(inbox, count + by)
    Get(reply_to:) -> {
      process.send(reply_to, count)
      loop(inbox, count)
    }
    Stop -> Nil
  }
}

// ANCHOR_END: start

// ANCHOR: api
pub fn increment(counter: Subject(Message), by amount: Int) -> Nil {
  process.send(counter, Increment(by: amount))
}

pub fn get(counter: Subject(Message)) -> Int {
  process.call(counter, waiting: 1000, sending: Get)
}

pub fn stop(counter: Subject(Message)) -> Nil {
  process.send(counter, Stop)
}
// ANCHOR_END: api
