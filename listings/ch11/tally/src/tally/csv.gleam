//// Just enough CSV: commas separate fields, and a field wrapped in double
//// quotes may contain commas (and "" for a literal quote).

import gleam/list
import gleam/string

// ANCHOR: csv
pub type CsvError {
  UnterminatedQuote
}

pub fn parse_line(line: String) -> Result(List(String), CsvError) {
  fields(string.to_graphemes(line), "", [], False)
}

fn fields(
  chars: List(String),
  field: String,
  done: List(String),
  in_quotes: Bool,
) -> Result(List(String), CsvError) {
  case chars, in_quotes {
    // End of the line: finish the last field.
    [], False -> Ok(list.reverse([field, ..done]))
    [], True -> Error(UnterminatedQuote)

    // Inside quotes: "" is a literal quote, a lone " closes the quotes.
    ["\"", "\"", ..rest], True -> fields(rest, field <> "\"", done, True)
    ["\"", ..rest], True -> fields(rest, field, done, False)

    // Outside quotes: " opens them, and a comma ends the field.
    ["\"", ..rest], False -> fields(rest, field, done, True)
    [",", ..rest], False -> fields(rest, "", [field, ..done], False)

    // Anything else is part of the current field.
    [char, ..rest], _ -> fields(rest, field <> char, done, in_quotes)
  }
}
// ANCHOR_END: csv
