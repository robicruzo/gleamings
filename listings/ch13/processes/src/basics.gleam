import gleam/erlang/process
import gleam/int

// ANCHOR: spawn
pub fn first_process() -> String {
  let results = process.new_subject()

  process.spawn(fn() {
    let answer = 6 * 7
    process.send(results, "The answer is " <> int.to_string(answer))
  })

  case process.receive(results, within: 1000) {
    Ok(message) -> message
    Error(Nil) -> "No reply within a second"
  }
}

// ANCHOR_END: spawn

// ANCHOR: order
pub fn messages_arrive_in_order() -> List(Int) {
  let inbox = process.new_subject()
  process.spawn(fn() {
    process.send(inbox, 1)
    process.send(inbox, 2)
    process.send(inbox, 3)
  })
  let assert Ok(a) = process.receive(inbox, 1000)
  let assert Ok(b) = process.receive(inbox, 1000)
  let assert Ok(c) = process.receive(inbox, 1000)
  [a, b, c]
}

// ANCHOR_END: order

// ANCHOR: timeout
pub fn nobody_answers() -> Result(String, Nil) {
  let inbox: process.Subject(String) = process.new_subject()
  process.receive(inbox, within: 50)
}
// ANCHOR_END: timeout
