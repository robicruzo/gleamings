//// Amounts of money, stored as a whole number of cents.

import gleam/int
import gleam/list
import gleam/string

// ANCHOR: parse
/// Parse an amount like "-4.50", "3200.00", "12.5" or "-60" into cents.
pub fn parse(text: String) -> Result(Int, Nil) {
  let #(sign, unsigned) = case string.trim(text) {
    "-" <> rest -> #(-1, rest)
    "+" <> rest -> #(1, rest)
    other -> #(1, other)
  }
  case string.split(unsigned, ".") {
    [whole] -> whole_cents(whole, "00", sign)
    [whole, fraction] ->
      case string.length(fraction) {
        1 -> whole_cents(whole, fraction <> "0", sign)
        2 -> whole_cents(whole, fraction, sign)
        _ -> Error(Nil)
      }
    _ -> Error(Nil)
  }
}

fn whole_cents(whole: String, cents: String, sign: Int) -> Result(Int, Nil) {
  case all_digits(whole), all_digits(cents) {
    True, True -> {
      let assert Ok(whole) = int.parse(whole) as "checked: only digits"
      let assert Ok(cents) = int.parse(cents) as "checked: only digits"
      Ok(sign * { whole * 100 + cents })
    }
    _, _ -> Error(Nil)
  }
}

fn all_digits(text: String) -> Bool {
  text != ""
  && list.all(string.to_graphemes(text), fn(char) {
    string.contains("0123456789", char)
  })
}

// ANCHOR_END: parse

// ANCHOR: format
/// Format cents for people: -115000 becomes "-1,150.00".
pub fn format(cents: Int) -> String {
  let sign = case cents < 0 {
    True -> "-"
    False -> ""
  }
  let cents = int.absolute_value(cents)
  let whole = group_thousands(int.to_string(cents / 100))
  let fraction = string.pad_start(int.to_string(cents % 100), 2, "0")
  sign <> whole <> "." <> fraction
}

fn group_thousands(digits: String) -> String {
  case string.length(digits) > 3 {
    False -> digits
    True ->
      group_thousands(string.drop_end(digits, 3))
      <> ","
      <> string.slice(digits, string.length(digits) - 3, 3)
  }
}
// ANCHOR_END: format
