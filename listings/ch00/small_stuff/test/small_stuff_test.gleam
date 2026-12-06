//// Every claim Chapter 0 makes about how Gleam behaves, checked.

import gleam/dict
import gleam/float
import gleam/int
import gleam/list
import gleam/string
import gleeunit

pub fn main() -> Nil {
  gleeunit.main()
}

pub fn integer_division_test() {
  assert 7 / 2 == 3
  assert -7 / 2 == -3
  assert 7 % 3 == 1
  assert -7 % 3 == -1
  assert int.modulo(-7, 3) == Ok(2)
  assert 1 / 0 == 0
  assert 7 % 0 == 0
  assert int.divide(1, 0) == Error(Nil)
}

pub fn float_test() {
  assert 1.0 /. 0.0 == 0.0
  assert 0.1 +. 0.2 == 0.30000000000000004
  assert float.round(2.5) == 3
  assert float.truncate(2.9) == 2
  assert int.to_float(3) == 3.0
  assert float.divide(1.0, 0.0) == Error(Nil)
}

pub fn big_ints_test() {
  assert 1_000_000_000_000 * 1_000_000_000_000
    == 1_000_000_000_000_000_000_000_000
  assert v(0xff) == 255
  assert v(0b1010) == 10
}

pub fn string_test() {
  assert "Hello, " <> "Joe" == "Hello, Joe"
  assert string.length("naïve") == 5
  assert string.length("👩‍👩‍👧") == 1
  assert string.uppercase("gleam") == "GLEAM"
  assert string.split("a,b,c", ",") == ["a", "b", "c"]
  assert string.inspect([1, 2]) == "[1, 2]"
  assert string.inspect("hi") == "\"hi\""
  assert int.to_string(42) == "42"
  assert int.parse("42") == Ok(42)
  assert int.parse("forty-two") == Error(Nil)
}

pub fn bool_and_equality_test() {
  assert { True && False } == False
  assert !True == False
  assert v([1, 2, 3]) == [1, 2, 3]
  assert v(#(1, "a")) == #(1, "a")
  assert v("abc") != "abd"
}

pub fn list_test() {
  let rest = [2, 3]
  assert [1, ..rest] == [1, 2, 3]
  assert rest == [2, 3]
  assert list.length([1, 2, 3]) == 3
  assert list.first([1, 2, 3]) == Ok(1)
  assert list.first([]) == Error(Nil)
  assert list.reverse([1, 2, 3]) == [3, 2, 1]
  assert list.contains([1, 2, 3], 2)
}

pub fn tuple_test() {
  let point = #(3, 4)
  assert point.0 == 3
  assert point.1 == 4
  let #(x, y) = point
  assert x + y == 7
}

pub fn pipe_test() {
  let result =
    "  Gleam  "
    |> string.trim
    |> string.lowercase
    |> string.append(" rocks")
  assert result == "gleam rocks"
  assert string.append("a", "b") == "ab"
}

pub fn more_claims_test() {
  assert -10 / 4 == -2
  assert 10 % 0 == 0
  assert float.floor(2.9) == 2.0
  assert list.filter([1, 2, 3, 4], int.is_even) == [2, 4]
  assert list.map([1, 2, 3], fn(x) { x * 10 }) == [10, 20, 30]
  let average = { 1.0 +. 2.0 } /. 2.0
  assert average == 1.5
  assert string.length("hello" <> " " <> "world") == 11
}

pub fn dict_test() {
  let ages = dict.from_list([#("Ada", 36), #("Grace", 45)])
  assert dict.get(ages, "Ada") == Ok(36)
  assert dict.get(ages, "Linus") == Error(Nil)
  let older = dict.insert(ages, "Ada", 37)
  assert dict.get(older, "Ada") == Ok(37)
  assert dict.get(ages, "Ada") == Ok(36)
}

fn v(x: a) -> a {
  x
}
