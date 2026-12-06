//// Chapter 15 exercises: Let It Crash
////
//// The counter actor below is finished. Your job is to start it in the
//// right ways and put it under supervision.

import gleam/erlang/process.{type Name, type Subject}
import gleam/otp/actor
import gleam/otp/factory_supervisor as factory
import gleam/otp/static_supervisor.{type Supervisor} as supervisor
import gleam/otp/supervision.{type ChildSpecification}

pub type Message {
  Increment
  Get(reply_to: Subject(Int))
  /// Crash on purpose.
  Crash
  /// Stop normally (not a crash).
  Finish
}

fn handle_message(count: Int, message: Message) -> actor.Next(Int, Message) {
  case message {
    Increment -> actor.continue(count + 1)
    Get(reply_to:) -> {
      process.send(reply_to, count)
      actor.continue(count)
    }
    Crash -> panic as "asked to crash"
    Finish -> actor.stop()
  }
}

/// Exercise 15.1
/// Start a counter actor (initial count 0, using `handle_message`) that is
/// registered under `name`, so it can be reached with
/// `process.named_subject(name)`.
///
pub fn start_counter(
  name: Name(Message),
) -> actor.StartResult(Subject(Message)) {
  // SOLUTION 15.1: actor.new(0) |> actor.named(name) |> actor.on_message(handle_message) |> actor.start
  actor.new(0)
  |> actor.named(name)
  |> actor.on_message(handle_message)
  |> actor.start
  // END
}

/// Exercise 15.2
/// A child specification that tells a supervisor how to start the counter.
///
pub fn counter_child(
  name: Name(Message),
) -> ChildSpecification(Subject(Message)) {
  // SOLUTION 15.2: supervision.worker(fn() { start_counter(name) })
  supervision.worker(fn() { start_counter(name) })
  // END
}

/// Exercise 15.3
/// Start a one-for-one supervisor with the counter as its only child.
///
pub fn start_tree(name: Name(Message)) -> actor.StartResult(Supervisor) {
  // SOLUTION 15.3: supervisor.new(supervisor.OneForOne) |> supervisor.add(...) |> supervisor.start
  supervisor.new(supervisor.OneForOne)
  |> supervisor.add(counter_child(name))
  |> supervisor.start
  // END
}

/// Exercise 15.4
/// Like `counter_child`, but the counter should only be restarted if it
/// CRASHES, not if it stops normally (with `Finish`).
///
/// Hint: `supervision.restart(spec, supervision.Transient)`
///
pub fn transient_counter_child(
  name: Name(Message),
) -> ChildSpecification(Subject(Message)) {
  // SOLUTION 15.4: counter_child(name) |> supervision.restart(supervision.Transient)
  counter_child(name)
  |> supervision.restart(supervision.Transient)
  // END
}

/// Exercise 15.5
/// Start a factory supervisor that can start any number of independent,
/// UNNAMED counters on demand. Its child argument is Nil.
///
/// Hint: `factory.worker_child(fn(_: Nil) { ... }) |> factory.start`
///
pub fn start_counter_factory() -> actor.StartResult(
  factory.Supervisor(Nil, Subject(Message)),
) {
  // SOLUTION 15.5: worker_child with a template that starts an unnamed counter
  factory.worker_child(fn(_: Nil) {
    actor.new(0)
    |> actor.on_message(handle_message)
    |> actor.start
  })
  |> factory.start
  // END
}
