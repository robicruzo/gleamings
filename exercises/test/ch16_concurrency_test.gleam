import ch16_concurrency as ex
import gleam/dict
import gleam/erlang/process
import gleam/list

pub fn ex01_first_ok_test() {
  let slow_ok = fn() {
    process.sleep(300)
    Ok("slow")
  }
  let fast_ok = fn() {
    process.sleep(10)
    Ok("fast")
  }
  let fail = fn() { Error("nope") }
  assert ex.first_ok([slow_ok, fail, fast_ok]) == Ok("fast")
  assert ex.first_ok([fail, fail]) == Error(Nil)
  assert ex.first_ok([]) == Error(Nil)
}

pub fn ex02_parallel_word_count_test() {
  assert ex.parallel_word_count(["a b a", "B c", "", "A  a"])
    == dict.from_list([#("a", 4), #("b", 2), #("c", 1)])
  assert ex.parallel_word_count([]) == dict.new()
}

pub fn ex03_run_later_test() {
  let log = process.new_subject()
  let _ = ex.run_later(20, fn() { process.send(log, "ran") })
  assert process.receive(log, 500) == Ok("ran")

  let cancel = ex.run_later(50, fn() { process.send(log, "should not run") })
  process.send(cancel, Nil)
  assert process.receive(log, 150) == Error(Nil)
}

pub fn ex04_pool_map_test() {
  let items = list.repeat(0, 100) |> list.index_map(fn(_, i) { i })
  assert ex.pool_map(items, 4, fn(n) { n * n })
    == list.map(items, fn(n) { n * n })
  assert ex.pool_map([], 3, fn(n) { n }) == []

  // Four workers, eight jobs of 50ms each: about 100ms, not 400ms.
  let busy = process.new_subject()
  let _ =
    ex.pool_map([1, 2, 3, 4, 5, 6, 7, 8], 4, fn(n) {
      process.send(busy, process.self())
      process.sleep(50)
      n
    })
  let workers =
    list.repeat(Nil, 8)
    |> list.map(fn(_) {
      let assert Ok(pid) = process.receive(busy, 100)
      pid
    })
    |> list.unique
  assert list.length(workers) == 4
}
