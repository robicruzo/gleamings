//// Chapter 13 exercises: Processes
////
//// Every test here has a 5-second limit. If a test "times out", something
//// is waiting for a message that never arrives: check who owns each Subject
//// and who is supposed to send to it.

import gleam/erlang/process.{type Subject}
import gleam/int
import gleam/list
import gleam/string

/// Exercise 13.1
/// Run `work` in a new process and wait for its result, at most `timeout`
/// milliseconds. Return Error(Nil) if it takes too long.
///
pub fn with_timeout(work: fn() -> a, timeout: Int) -> Result(a, Nil) {
  // SOLUTION 13.1: new_subject, spawn a process that sends work() to it, receive within timeout
  let reply = process.new_subject()
  process.spawn_unlinked(fn() { process.send(reply, work()) })
  process.receive(reply, within: timeout)
  // END
}

/// Exercise 13.2
/// Apply `f` to every item, each in its own process, and return the results
/// in the original order.
///
/// Hint: have each process send back #(index, result). Collect exactly as
/// many replies as there are items, then sort by index.
///
pub fn parallel_map(items: List(a), f: fn(a) -> b) -> List(b) {
  // SOLUTION 13.2: list.index_map to spawn; collect replies; list.sort by index
  let replies = process.new_subject()
  let count =
    items
    |> list.index_map(fn(item, index) {
      process.spawn(fn() { process.send(replies, #(index, f(item))) })
    })
    |> list.length
  collect(replies, count, [])
  |> list.sort(fn(a, b) { int.compare(a.0, b.0) })
  |> list.map(fn(pair) { pair.1 })
  // END
}

// SOLUTION 13.2: (helper)
fn collect(
  replies: Subject(#(Int, b)),
  remaining: Int,
  acc: List(#(Int, b)),
) -> List(#(Int, b)) {
  case remaining {
    0 -> acc
    _ -> {
      let assert Ok(reply) = process.receive(replies, within: 4000)
      collect(replies, remaining - 1, [reply, ..acc])
    }
  }
}

// END

/// Exercise 13.3
/// Run both functions at the same time, each in its own process, and return
/// the result of whichever finishes first.
///
/// Hint: one subject is enough if both processes send to it.
///
pub fn race(a: fn() -> x, b: fn() -> x) -> x {
  // SOLUTION 13.3: spawn two processes sending to one subject; receive the first reply
  let winner = process.new_subject()
  process.spawn_unlinked(fn() { process.send(winner, a()) })
  process.spawn_unlinked(fn() { process.send(winner, b()) })
  let assert Ok(result) = process.receive(winner, within: 4000)
  result
  // END
}

/// Exercise 13.4
/// Does `work` crash? Run it in an unlinked process (so its crash can't take
/// us down with it), monitor that process, and wait for the Down message.
/// Return True for an abnormal exit, False for a normal one.
///
pub fn crashes(work: fn() -> a) -> Bool {
  // SOLUTION 13.4: spawn_unlinked, monitor, select_specific_monitor, match on the reason
  let pid = process.spawn_unlinked(fn() { work() })
  let monitor = process.monitor(pid)
  let selector =
    process.new_selector()
    |> process.select_specific_monitor(monitor, fn(down) { down })
  case process.selector_receive(selector, within: 4000) {
    Ok(process.ProcessDown(reason: process.Normal, ..)) -> False
    _ -> True
  }
  // END
}

pub type ShoutRequest {
  Shout(text: String, reply_to: Subject(String))
}

/// Exercise 13.5
/// Start a long-lived process that answers Shout requests with the text in
/// upper case, and return the subject other processes use to talk to it.
///
/// Hint: use the handshake pattern from Listing 13-6 and a recursive loop
/// that calls `process.receive_forever`.
///
pub fn start_shouter() -> Subject(ShoutRequest) {
  // SOLUTION 13.5: handshake: spawn, create inbox in the child, send it back, loop forever
  let handshake = process.new_subject()
  process.spawn(fn() {
    let inbox = process.new_subject()
    process.send(handshake, inbox)
    shout_loop(inbox)
  })
  let assert Ok(inbox) = process.receive(handshake, within: 1000)
  inbox
  // END
}

// SOLUTION 13.5: (helper)
fn shout_loop(inbox: Subject(ShoutRequest)) -> Nil {
  let Shout(text:, reply_to:) = process.receive_forever(inbox)
  process.send(reply_to, string.uppercase(text))
  shout_loop(inbox)
}

// END

/// Exercise 13.6
/// Ask the shouter to shout. Use `process.call` with a 1 second timeout.
///
pub fn shout(shouter: Subject(ShoutRequest), text: String) -> String {
  // SOLUTION 13.6: process.call(shouter, 1000, Shout(text, _))
  process.call(shouter, 1000, Shout(text, _))
  // END
}
