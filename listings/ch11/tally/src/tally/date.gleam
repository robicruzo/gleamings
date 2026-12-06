//// Calendar dates, validated.

import gleam/int
import gleam/order.{type Order}
import gleam/string

// ANCHOR: date
pub type Date {
  Date(year: Int, month: Int, day: Int)
}

/// Parse an ISO date such as "2026-01-31". Impossible dates are rejected.
pub fn parse(text: String) -> Result(Date, Nil) {
  case string.split(text, "-") {
    [year, month, day] ->
      case int.parse(year), int.parse(month), int.parse(day) {
        Ok(year), Ok(month), Ok(day) ->
          case month >= 1 && month <= 12 && day >= 1 {
            True ->
              case day <= days_in_month(year, month) {
                True -> Ok(Date(year:, month:, day:))
                False -> Error(Nil)
              }
            False -> Error(Nil)
          }
        _, _, _ -> Error(Nil)
      }
    _ -> Error(Nil)
  }
}

fn days_in_month(year: Int, month: Int) -> Int {
  case month {
    2 ->
      case year % 4 == 0 && { year % 100 != 0 || year % 400 == 0 } {
        True -> 29
        False -> 28
      }
    4 | 6 | 9 | 11 -> 30
    _ -> 31
  }
}

// ANCHOR_END: date

// ANCHOR: helpers
/// "2026-01", for grouping by month.
pub fn month_key(date: Date) -> String {
  int.to_string(date.year) <> "-" <> pad(date.month)
}

pub fn to_string(date: Date) -> String {
  month_key(date) <> "-" <> pad(date.day)
}

pub fn compare(a: Date, b: Date) -> Order {
  int.compare(a.year, b.year)
  |> order.break_tie(int.compare(a.month, b.month))
  |> order.break_tie(int.compare(a.day, b.day))
}

fn pad(n: Int) -> String {
  string.pad_start(int.to_string(n), 2, "0")
}
// ANCHOR_END: helpers
