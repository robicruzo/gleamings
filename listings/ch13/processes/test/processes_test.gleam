import basics
import counter
import gleeunit
import many
import monitoring
import selecting

pub fn main() -> Nil {
  gleeunit.main()
}

pub fn basics_test() {
  assert basics.first_process() == "The answer is 42"
  assert basics.messages_arrive_in_order() == [1, 2, 3]
  assert basics.nobody_answers() == Error(Nil)
}

pub fn many_test() {
  let n = 100_000
  assert many.sum_of_squares(n) == n * { n + 1 } * { 2 * n + 1 } / 6
}

pub fn counter_test() {
  let c = counter.start()
  assert counter.get(c) == 0
  counter.increment(c, by: 2)
  counter.increment(c, by: 3)
  assert counter.get(c) == 5
  counter.stop(c)
}

pub fn selector_test() {
  assert selecting.first_event() == Ok(selecting.Temperature(21.5))
}

pub fn monitor_test() {
  assert monitoring.watch_a_crash()
    == "the worker crashed, but we're still running"
}
