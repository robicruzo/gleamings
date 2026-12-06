//// Chapter 16 exercises: Concurrency Patterns

import gleam/dict.{type Dict}
import gleam/erlang/process.{type Subject}
import gleam/int
import gleam/list
import gleam/option.{None, Some}
import gleam/string

/// Exercise 16.1
/// Run every task concurrently and return the first result that is Ok.
/// If every task returns an Error, return Error(Nil). Don't wait for slow
/// tasks once you have an Ok.
///
/// Hint: count the failures as they arrive; when failures == number of
/// tasks, you know nothing will succeed.
///
pub fn first_ok(tasks: List(fn() -> Result(a, e))) -> Result(a, Nil) {
  todo as "16.1: spawn each task sending its Result to one subject; loop receiving, counting errors"
}

/// Exercise 16.2
/// Count the words in many documents in parallel (one process per document),
/// then merge the counts. Words are separated by spaces and compared in
/// lower case; ignore empty strings.
///
pub fn parallel_word_count(documents: List(String)) -> Dict(String, Int) {
  todo as "16.2: spawn per document sending a Dict; receive them all; dict.combine"
}

/// Exercise 16.3
/// Start a process that waits `delay` milliseconds and then calls `f`,
/// unless it is cancelled first. Return a subject; sending Nil to it cancels.
///
/// This is how "debounce" and "do this later unless..." features work.
///
/// Hint: in the new process, wait on its own subject with
/// `process.receive(inbox, within: delay)`: a message means "cancelled",
/// a timeout means "time to run".
///
pub fn run_later(delay: Int, f: fn() -> Nil) -> Subject(Nil) {
  todo as "16.3: handshake to get the child's inbox; child does receive(inbox, within: delay)"
}

/// Exercise 16.4
/// Process `items` with `f` using exactly `workers` long-lived worker
/// processes that each take the next item from a shared queue. Return the
/// results in the original order.
///
/// The queue is given: `start_queue` returns a subject; `next_job` asks it
/// for the next #(index, item), or Error(Nil) when the work is done.
///
/// Each worker should loop: ask for a job, run f, send #(index, result) to
/// a results subject, repeat until there are no jobs left.
///
pub fn pool_map(items: List(a), workers: Int, f: fn(a) -> b) -> List(b) {
  todo as "16.4: start_queue, spawn `workers` looping workers, collect length(items) results, sort"
}

// ---------------------------------------------------------------------------
// A ready-made job queue for exercise 16.4. No need to edit.
// ---------------------------------------------------------------------------

pub type QueueMessage(a) {
  NextJob(reply_to: Subject(Result(#(Int, a), Nil)))
}

pub fn start_queue(items: List(a)) -> Subject(QueueMessage(a)) {
  let handshake = process.new_subject()
  process.spawn(fn() {
    let inbox = process.new_subject()
    process.send(handshake, inbox)
    queue_loop(inbox, list.index_map(items, fn(item, i) { #(i, item) }))
  })
  let assert Ok(queue) = process.receive(handshake, within: 1000)
  queue
}

fn queue_loop(inbox: Subject(QueueMessage(a)), jobs: List(#(Int, a))) -> Nil {
  let NextJob(reply_to:) = process.receive_forever(inbox)
  case jobs {
    [] -> {
      process.send(reply_to, Error(Nil))
      queue_loop(inbox, [])
    }
    [job, ..rest] -> {
      process.send(reply_to, Ok(job))
      queue_loop(inbox, rest)
    }
  }
}

pub fn next_job(queue: Subject(QueueMessage(a))) -> Result(#(Int, a), Nil) {
  process.call(queue, 1000, NextJob)
}
