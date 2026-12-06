// ANCHOR: all
import gleam/list
import gleeunit
import roman

pub fn main() -> Nil {
  gleeunit.main()
}

pub fn to_roman_test() {
  let cases = [
    #(1, "I"),
    #(2, "II"),
    #(4, "IV"),
    #(5, "V"),
    #(9, "IX"),
    #(14, "XIV"),
    #(40, "XL"),
    #(90, "XC"),
    #(400, "CD"),
    #(1994, "MCMXCIV"),
    #(2026, "MMXXVI"),
    #(3999, "MMMCMXCIX"),
  ]
  list.each(cases, fn(c) {
    let #(number, expected) = c
    assert roman.to_roman(number) == expected
  })
}
// ANCHOR_END: all
