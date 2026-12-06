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
  todo as "13.1: new_subject, spawn a process that sends work() to it, receive within timeout"
}

/// Exercise 13.2
/// Apply `f` to every item, each in its own process, and return the results
/// in the original order.
///
/// Hint: have each process send back #(index, result). Collect exactly as
/// many replies as there are items, then sort by index.
///
pub fn parallel_map(items: List(a), f: fn(a) -> b) -> List(b) {
  todo as "13.2: list.index_map to spawn; collect replies; list.sort by index"
}

/// Exercise 13.3
/// Run both functions at the same time, each in its own process, and return
/// the result of whichever finishes first.
///
/// Hint: one subject is enough if both processes send to it.
///
pub fn race(a: fn() -> x, b: fn() -> x) -> x {
  todo as "13.3: spawn two processes sending to one subject; receive the first reply"
}

/// Exercise 13.4
/// Does `work` crash? Run it in an unlinked process (so its crash can't take
/// us down with it), monitor that process, and wait for the Down message.
/// Return True for an abnormal exit, False for a normal one.
///
pub fn crashes(work: fn() -> a) -> Bool {
  todo as "13.4: spawn_unlinked, monitor, select_specific_monitor, match on the reason"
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
  todo as "13.5: handshake: spawn, create inbox in the child, send it back, loop forever"
}

/// Exercise 13.6
/// Ask the shouter to shout. Use `process.call` with a 1 second timeout.
///
pub fn shout(shouter: Subject(ShoutRequest), text: String) -> String {
  todo as "13.6: process.call(shouter, 1000, Shout(text, _))"
}
