import ch10_testing as ex
import gleam/list

pub fn ex01_is_leap_year_test() {
  assert ex.is_leap_year(2024)
  assert !ex.is_leap_year(2023)
  assert !ex.is_leap_year(1900)
  assert ex.is_leap_year(2000)
  assert !ex.is_leap_year(2100)
}

pub fn ex02_wrap_test() {
  assert ex.wrap("the quick brown fox", 10) == ["the quick", "brown fox"]
  assert ex.wrap("hello", 10) == ["hello"]
  assert ex.wrap("", 10) == []
  assert ex.wrap("a  b   c", 3) == ["a b", "c"]
  assert ex.wrap("supercalifragilistic is long", 10)
    == ["supercalifragilistic", "is long"]
  assert ex.wrap("one two three", 7) == ["one two", "three"]
}

pub fn ex03_parse_duration_test() {
  assert ex.parse_duration("1h30m") == Ok(5400)
  assert ex.parse_duration("45s") == Ok(45)
  assert ex.parse_duration("2h") == Ok(7200)
  assert ex.parse_duration("1h1m1s") == Ok(3661)
  assert ex.parse_duration("90m") == Ok(5400)
  assert ex.parse_duration("1x") == Error(Nil)
  assert ex.parse_duration("") == Error(Nil)
  assert ex.parse_duration("10") == Error(Nil)
  assert ex.parse_duration("m") == Error(Nil)
  assert ex.parse_duration("5s1h") == Error(Nil)
}

pub fn ex04_bowling_score_test() {
  assert ex.bowling_score(list.repeat(0, 20)) == 0
  assert ex.bowling_score(list.repeat(1, 20)) == 20
  assert ex.bowling_score([5, 5, 3, ..list.repeat(0, 17)]) == 16
  assert ex.bowling_score([10, 3, 4, ..list.repeat(0, 16)]) == 24
  assert ex.bowling_score(list.repeat(10, 12)) == 300
  assert ex.bowling_score(list.repeat(5, 21)) == 150
}
