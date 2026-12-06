import gleam/string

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

// ANCHOR: to_roman
/// Convert a number from 1 to 3999 into Roman numerals.
pub fn to_roman(number: Int) -> Result(String, Nil) {
  case number >= 1 && number <= 3999 {
    True -> Ok(convert(number, numerals, ""))
    False -> Error(Nil)
  }
}

// ANCHOR_END: to_roman

fn convert(number: Int, numerals: List(#(Int, String)), acc: String) -> String {
  case numerals {
    [] -> acc
    [#(value, symbol), ..] if number >= value ->
      convert(number - value, numerals, acc <> symbol)
    [_, ..smaller] -> convert(number, smaller, acc)
  }
}

// ANCHOR: from_roman
/// Parse Roman numerals written in standard form, such as "MCMXCIV".
pub fn from_roman(text: String) -> Result(Int, Nil) {
  let number = parse(string.uppercase(text), numerals, 0)
  // Only accept the canonical spelling: "IIII" parses to 4, but 4 is "IV".
  case to_roman(number) {
    Ok(canonical) if canonical == text -> Ok(number)
    _ -> Error(Nil)
  }
}

fn parse(text: String, numerals: List(#(Int, String)), acc: Int) -> Int {
  case numerals {
    [] -> acc
    [#(value, symbol), ..smaller] ->
      case string.starts_with(text, symbol) {
        True ->
          parse(
            string.drop_start(text, string.length(symbol)),
            numerals,
            acc + value,
          )
        False -> parse(text, smaller, acc)
      }
  }
}
// ANCHOR_END: from_roman
