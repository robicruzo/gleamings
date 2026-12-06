// ANCHOR: all
const numerals = [
  #(1000, "M"),
  #(900, "CM"),
  #(500, "D"),
  #(400, "CD"),
  #(100, "C"),
  #(90, "XC"),
  #(50, "L"),
  #(40, "XL"),
  #(10, "X"),
  #(9, "IX"),
  #(5, "V"),
  #(4, "IV"),
  #(1, "I"),
]

pub fn to_roman(number: Int) -> String {
  convert(number, numerals, "")
}

fn convert(number: Int, numerals: List(#(Int, String)), acc: String) -> String {
  case numerals {
    [] -> acc
    [#(value, symbol), ..] if number >= value ->
      convert(number - value, numerals, acc <> symbol)
    [_, ..smaller] -> convert(number, smaller, acc)
  }
}
// ANCHOR_END: all
