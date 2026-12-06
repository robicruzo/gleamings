import gleam/erlang/process
import gleam/list

// ANCHOR: gather
type Event(a) {
  Finished(a)
  TimeUp
}

/// Run every task concurrently and collect the results that arrive within
/// `milliseconds`. Returns the results (in the order they finished) and how
/// many tasks didn't finish in time.
pub fn gather(
  tasks: List(fn() -> a),
  within milliseconds: Int,
) -> #(List(a), Int) {
  let results = process.new_subject()
  let deadline = process.new_subject()

  list.each(tasks, fn(task) {
    process.spawn_unlinked(fn() { process.send(results, task()) })
  })
  process.send_after(deadline, milliseconds, Nil)

  let selector =
    process.new_selector()
    |> process.select_map(results, Finished)
    |> process.select_map(deadline, fn(_) { TimeUp })

  let finished = wait(selector, list.length(tasks), [])
  #(finished, list.length(tasks) - list.length(finished))
}

fn wait(
  selector: process.Selector(Event(a)),
  remaining: Int,
  done: List(a),
) -> List(a) {
  case remaining {
    0 -> list.reverse(done)
    _ ->
      case process.selector_receive_forever(selector) {
        Finished(value) -> wait(selector, remaining - 1, [value, ..done])
        TimeUp -> list.reverse(done)
      }
  }
}
// ANCHOR_END: gather
