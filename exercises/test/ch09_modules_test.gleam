import ch09_modules.{Combiner, Pair} as ex
import gleam/int
import gleam/result
import gleam/string

pub fn ex01_swap_test() {
  assert ex.swap(Pair(1, "one")) == Pair("one", 1)
}

pub fn ex02_map_both_test() {
  assert ex.map_both(Pair(2, 3), fn(x) { x * 10 }) == Pair(20, 30)
  assert ex.map_both(Pair("a", "bcd"), string.length) == Pair(1, 3)
}

pub fn ex03_push_test() {
  let stack = ex.new_stack() |> ex.push(1) |> ex.push(2)
  assert ex.peek(stack) == Ok(2)
}

pub fn ex04_peek_test() {
  assert ex.peek(ex.new_stack()) == Error(Nil)
  assert ex.peek(ex.new_stack() |> ex.push("x")) == Ok("x")
}

pub fn ex05_pop_test() {
  let stack = ex.new_stack() |> ex.push(1) |> ex.push(2)
  let assert Ok(#(top, rest)) = ex.pop(stack)
  assert top == 2
  assert ex.peek(rest) == Ok(1)
  let assert Ok(#(_, empty)) = ex.pop(rest)
  assert ex.pop(empty) == Error(Nil)
}

pub fn ex06_percent_test() {
  assert ex.percent(42) |> result.is_ok
  assert ex.percent(0) |> result.is_ok
  assert ex.percent(100) |> result.is_ok
  assert ex.percent(101) |> result.map(ex.to_int)
    == Error("101 is not between 0 and 100")
  assert ex.percent(-1) |> result.map(ex.to_int)
    == Error("-1 is not between 0 and 100")
}

pub fn ex07_to_int_test() {
  assert ex.percent(42) |> result.map(ex.to_int) == Ok(42)
}

pub fn ex08_max_by_test() {
  assert ex.max_by(["bb", "a", "cc"], string.length) == Ok("bb")
  assert ex.max_by([3, -7, 5], int.absolute_value) == Ok(-7)
  assert ex.max_by([], string.length) == Error(Nil)
}

pub fn ex09_combine_all_test() {
  assert ex.combine_all([1, 2, 3], Combiner(0, int.add)) == 6
  assert ex.combine_all(["x", "y"], Combiner("", string.append)) == "xy"
  assert ex.combine_all([], Combiner(1, int.multiply)) == 1
}
