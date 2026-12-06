import deadline
import gleam/dict
import gleam/erlang/process
import gleam/int
import gleam/list
import gleeunit
import parallel
import pipeline
import ticker
import wordcount

pub fn main() -> Nil {
  gleeunit.main()
}

fn numbers() -> List(Int) {
  list.repeat(1, 500) |> list.index_map(fn(_, i) { i })
}

pub fn map_test() {
  assert parallel.map(numbers(), fn(n) { n * 2 })
    == list.map(numbers(), fn(n) { n * 2 })
  assert parallel.map([], fn(n) { n }) == []
}

pub fn map_bounded_test() {
  assert parallel.map_bounded(numbers(), 7, fn(n) { n + 1 })
    == list.map(numbers(), fn(n) { n + 1 })
  assert parallel.map_bounded([1, 2], 0, fn(n) { n }) == [1, 2]
}

pub fn wordcount_test() {
  let counts = wordcount.count_all(["a b a", "b c", "A"])
  assert counts == dict.from_list([#("a", 3), #("b", 2), #("c", 1)])
}

pub fn gather_test() {
  let #(done, late) =
    deadline.gather(
      [
        fn() { 1 },
        fn() {
          process.sleep(300)
          2
        },
        fn() {
          process.sleep(10)
          3
        },
      ],
      within: 100,
    )
  assert list.sort(done, int.compare) == [1, 3]
  assert late == 1
  assert deadline.gather([], within: 10) == #([], 0)
}

pub fn pipeline_test() {
  assert pipeline.run([1, 2, 3]) == ["#4", "#16", "#36"]
  assert pipeline.run([]) == []
}

pub fn ticker_test() {
  let reports = process.new_subject()
  let assert Ok(t) = ticker.start(10, reports)
  assert process.receive(reports, 1000) == Ok(1)
  assert process.receive(reports, 1000) == Ok(2)
  assert process.receive(reports, 1000) == Ok(3)
  ticker.stop(t)
}
