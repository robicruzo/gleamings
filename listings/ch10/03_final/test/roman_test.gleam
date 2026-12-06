import gleam/int
import gleam/list
import gleam/string
import gleeunit
import roman

pub fn main() -> Nil {
  gleeunit.main()
}

// ANCHOR: examples
const examples = [
  #(1, "I"),
  #(4, "IV"),
  #(9, "IX"),
  #(14, "XIV"),
  #(40, "XL"),
  #(90, "XC"),
  #(400, "CD"),
  #(1994, "MCMXCIV"),
  #(3999, "MMMCMXCIX"),
]

pub fn to_roman_examples_test() {
  use #(number, numeral) <- list.each(examples)
  assert roman.to_roman(number) == Ok(numeral)
}

pub fn from_roman_examples_test() {
  use #(number, numeral) <- list.each(examples)
  assert roman.from_roman(numeral) == Ok(number)
}

// ANCHOR_END: examples

// ANCHOR: errors
pub fn out_of_range_test() {
  assert roman.to_roman(0) == Error(Nil)
  assert roman.to_roman(-5) == Error(Nil)
  assert roman.to_roman(4000) == Error(Nil)
}

pub fn invalid_numerals_test() {
  assert roman.from_roman("") == Error(Nil)
  assert roman.from_roman("IIII") == Error(Nil)
  assert roman.from_roman("VX") == Error(Nil)
  assert roman.from_roman("hello") == Error(Nil)
}

// ANCHOR_END: errors

// ANCHOR: properties
pub fn round_trip_property_test() {
  use _, number <- int.range(from: 1, to: 4000, with: Nil)
  let assert Ok(numeral) = roman.to_roman(number)
  assert roman.from_roman(numeral) == Ok(number)
}

pub fn never_more_than_three_in_a_row_property_test() {
  use _, number <- int.range(from: 1, to: 4000, with: Nil)
  let assert Ok(numeral) = roman.to_roman(number)
  use repeated <- list.each(["IIII", "XXXX", "CCCC", "MMMM"])
  assert !string.contains(numeral, repeated)
}
// ANCHOR_END: properties
