import by_example as ex
import gleam/option.{None, Some}
import gleeunit

pub fn main() -> Nil {
  gleeunit.main()
}

pub fn everything_test() {
  assert ex.values() == #(42, 0.75, "Lucy", True, Nil)
  assert ex.arithmetic() == ["13", "3", "1", "3.5", "10.5"]
  assert ex.strings()
    == ["Hello, gleam!", "GLEAM", "a+b+c", "a, b, c", "[\"a\", \"b\"]"]
  assert ex.functions() == [8, 15, 6]
  assert ex.labels() == ["Hi, Bo", "Hello, Ada"]
  assert ex.describe(0) == "zero"
  assert ex.describe(2) == "small"
  assert ex.describe(-4) == "negative"
  assert ex.describe(99) == "big"
  assert ex.area(ex.Square(2.0)) == 4.0
  assert ex.records() == #("Ada", ex.User("Ada", 37))
  assert ex.lists() == [20, 40, 60]
  assert ex.sum([1, 2, 3]) == 6
  assert ex.tuples() == 6
  assert ex.dicts() == Ok(5)
  assert ex.parse_positive("5") == Ok(5)
  assert ex.parse_positive("-5") == Error("not positive")
  assert ex.parse_positive("five") == Error("not a number")
  assert ex.options(Some("Bo")) == "Hi, Bo"
  assert ex.options(None) == "Hi there"
  assert ex.fold() == #(6, "AB")
  assert ex.default_config == ex.Config(3, False)
}
