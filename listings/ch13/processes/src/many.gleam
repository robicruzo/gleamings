import gleam/erlang/process.{type Subject}
import gleam/int

// ANCHOR: many
pub fn sum_of_squares(n: Int) -> Int {
  let results = process.new_subject()

  int.range(from: 1, to: n + 1, with: Nil, run: fn(_, i) {
    process.spawn(fn() { process.send(results, i * i) })
    Nil
  })

  collect(results, n, 0)
}

fn collect(results: Subject(Int), remaining: Int, total: Int) -> Int {
  case remaining {
    0 -> total
    _ -> {
      let assert Ok(square) = process.receive(results, within: 5000)
      collect(results, remaining - 1, total + square)
    }
  }
}
// ANCHOR_END: many
