import gleam/order
import tally/date.{Date}

pub fn parse_test() {
  assert date.parse("2026-01-31") == Ok(Date(2026, 1, 31))
  assert date.parse("2024-02-29") == Ok(Date(2024, 2, 29))
}

pub fn impossible_dates_test() {
  assert date.parse("2026-02-29") == Error(Nil)
  assert date.parse("2026-02-31") == Error(Nil)
  assert date.parse("2026-13-01") == Error(Nil)
  assert date.parse("2026-04-31") == Error(Nil)
  assert date.parse("yesterday") == Error(Nil)
}

pub fn helpers_test() {
  assert date.month_key(Date(2026, 3, 9)) == "2026-03"
  assert date.to_string(Date(2026, 3, 9)) == "2026-03-09"
  assert date.compare(Date(2026, 3, 9), Date(2026, 3, 10)) == order.Lt
}
