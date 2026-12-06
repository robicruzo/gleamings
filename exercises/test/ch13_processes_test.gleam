import ch13_processes as ex
import gleam/erlang/process
import gleam/int
import gleam/list

pub fn ex01_with_timeout_test() {
  assert ex.with_timeout(fn() { 1 + 1 }, 500) == Ok(2)
  assert ex.with_timeout(
      fn() {
        process.sleep(300)
        "late"
      },
      50,
    )
    == Error(Nil)
}

pub fn ex02_parallel_map_test() {
  assert ex.parallel_map([1, 2, 3, 4], fn(x) { x * x }) == [1, 4, 9, 16]
  assert ex.parallel_map([], fn(x) { x }) == []
  let slow_first =
    ex.parallel_map([30, 1, 20], fn(ms) {
      process.sleep(ms)
      ms
    })
  assert slow_first == [30, 1, 20]
  let big = int.range(from: 0, to: 1000, with: [], run: list.prepend)
  assert ex.parallel_map(big, fn(x) { x + 1 }) == list.map(big, fn(x) { x + 1 })
}

pub fn ex03_race_test() {
  let slow = fn() {
    process.sleep(200)
    "slow"
  }
  let fast = fn() {
    process.sleep(10)
    "fast"
  }
  assert ex.race(slow, fast) == "fast"
  assert ex.race(fast, slow) == "fast"
}

pub fn ex04_crashes_test() {
  assert ex.crashes(fn() { panic as "boom" })
  assert !ex.crashes(fn() { 1 + 1 })
  let assert_fails = fn() {
    let assert Ok(_) = int.parse("nope")
    Nil
  }
  assert ex.crashes(assert_fails)
}

pub fn ex05_start_shouter_test() {
  let shouter = ex.start_shouter()
  let reply = process.new_subject()
  process.send(shouter, ex.Shout("hello", reply))
  assert process.receive(reply, 1000) == Ok("HELLO")
}

pub fn ex06_shout_test() {
  let shouter = ex.start_shouter()
  assert ex.shout(shouter, "hi") == "HI"
  assert ex.shout(shouter, "again") == "AGAIN"
}
