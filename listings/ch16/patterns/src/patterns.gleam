import deadline
import gleam/dict
import gleam/erlang/process
import gleam/int
import gleam/io
import gleam/string
import parallel
import pipeline
import wordcount

pub fn main() -> Nil {
  let squares =
    parallel.map_bounded([1, 2, 3, 4, 5, 6, 7, 8, 9, 10], 4, fn(n) { n * n })
  io.println("squares: " <> string.inspect(squares))

  let counts =
    wordcount.count_all([
      "the cat sat on the mat",
      "the dog sat on the log",
      "a cat and a dog",
    ])
  io.println(
    "the: "
    <> int.to_string(dict.get(counts, "the") |> unwrap)
    <> ", cat: "
    <> int.to_string(dict.get(counts, "cat") |> unwrap),
  )

  let #(done, late) =
    deadline.gather(
      [
        fn() { "fast" },
        fn() {
          process.sleep(20)
          "medium"
        },
        fn() {
          process.sleep(500)
          "slow"
        },
      ],
      within: 100,
    )
  io.println(
    "finished: "
    <> string.inspect(done)
    <> ", too late: "
    <> int.to_string(late),
  )

  io.println("pipeline: " <> string.inspect(pipeline.run([1, 2, 3])))
}

fn unwrap(r: Result(Int, Nil)) -> Int {
  case r {
    Ok(n) -> n
    Error(Nil) -> 0
  }
}
