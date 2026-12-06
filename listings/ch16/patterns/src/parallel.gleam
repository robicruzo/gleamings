import gleam/dict
import gleam/erlang/process.{type Subject}
import gleam/int
import gleam/list

// ANCHOR: map
/// Apply `f` to every item at the same time, one process per item.
/// Results come back in the original order.
pub fn map(items: List(a), f: fn(a) -> b) -> List(b) {
  let results = process.new_subject()
  let count =
    list.index_fold(items, 0, fn(count, item, index) {
      process.spawn(fn() { process.send(results, #(index, f(item))) })
      count + 1
    })
  collect(results, count, [])
}

fn collect(
  results: Subject(#(Int, b)),
  remaining: Int,
  acc: List(#(Int, b)),
) -> List(b) {
  case remaining {
    0 ->
      acc
      |> list.sort(fn(a, b) { int.compare(a.0, b.0) })
      |> list.map(fn(pair) { pair.1 })
    _ -> {
      let assert Ok(result) = process.receive(results, within: 60_000)
        as "a worker should reply within a minute"
      collect(results, remaining - 1, [result, ..acc])
    }
  }
}

// ANCHOR_END: map

// ANCHOR: bounded
/// Like `map`, but with at most `workers` processes running at once.
/// The items are dealt out round-robin, and each worker handles its share
/// one after another.
pub fn map_bounded(items: List(a), workers: Int, f: fn(a) -> b) -> List(b) {
  let workers = int.max(workers, 1)
  items
  |> list.index_map(fn(item, index) { #(index, item) })
  |> list.group(by: fn(pair) { pair.0 % workers })
  |> dict.values
  |> map(fn(share) { list.map(share, fn(pair) { #(pair.0, f(pair.1)) }) })
  |> list.flatten
  |> list.sort(fn(a, b) { int.compare(a.0, b.0) })
  |> list.map(fn(pair) { pair.1 })
}
// ANCHOR_END: bounded
