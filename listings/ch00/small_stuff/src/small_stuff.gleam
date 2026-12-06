// ANCHOR: all
import gleam/int
import gleam/io
import gleam/list
import gleam/string

pub fn main() -> Nil {
  let scores = [72, 88, 95, 61]
  let total = int.sum(scores)
  let average = int.to_float(total) /. int.to_float(list.length(scores))

  io.println("Total: " <> int.to_string(total))
  io.println("Average: " <> string.inspect(average))
  io.println(describe(average))
}

fn describe(average: Float) -> String {
  case average >. 75.0 {
    True -> "Above target"
    False -> "Below target"
  }
}
// ANCHOR_END: all
