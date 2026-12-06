import ch04_functions as ex
import gleam/int
import gleam/string

pub fn ex01_apply_three_times_test() {
  assert ex.apply_three_times(fn(x) { x + 1 }, 0) == 3
  assert ex.apply_three_times(fn(s) { s <> "a" }, "") == "aaa"
}

pub fn ex02_make_adder_test() {
  let add5 = ex.make_adder(5)
  assert add5(10) == 15
  assert ex.make_adder(-1)(0) == -1
}

pub fn ex03_compose_test() {
  let shout = ex.compose(string.trim, string.uppercase)
  assert shout("  hi ") == "HI"
  let length_then_double = ex.compose(string.length, fn(n) { n * 2 })
  assert length_then_double("four") == 8
}

pub fn ex04_slugify_test() {
  assert ex.slugify("  Hello World Again ") == "hello-world-again"
  assert ex.slugify("Gleam") == "gleam"
}

pub fn ex05_apply_all_test() {
  assert ex.apply_all([int.add(_, 1), int.multiply(_, 10)], 2) == 30
  assert ex.apply_all([], "unchanged") == "unchanged"
  assert ex.apply_all([string.reverse, string.uppercase], "abc") == "CBA"
}

pub fn ex06_count_where_test() {
  assert ex.count_where(["a", "bb", "ccc"], fn(w) { string.length(w) > 1 }) == 2
  assert ex.count_where([], fn(_) { True }) == 0
}

pub fn ex07_clamp_test() {
  assert ex.clamp(15, min: 0, max: 10) == 10
  assert ex.clamp(max: 10, min: 0, value: -3) == 0
  assert ex.clamp(min: 0, value: 5, max: 10) == 5
}

pub fn ex08_add_tax_test() {
  assert ex.add_tax([100, 250], percent: 20) == [120, 300]
  assert ex.add_tax([99], percent: 10) == [108]
  assert ex.add_tax([], percent: 50) == []
}
