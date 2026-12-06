//// Turning lines of a CSV file into transactions, with good error messages.

import gleam/int
import gleam/list
import gleam/result
import gleam/string
import tally/csv
import tally/date.{type Date}
import tally/money

// ANCHOR: types
pub type Transaction {
  Transaction(date: Date, description: String, category: String, amount: Int)
}

pub type RowError {
  RowError(line: Int, problem: Problem)
}

pub type Problem {
  WrongFieldCount(found: Int)
  BadDate(text: String)
  BadAmount(text: String)
  MissingCategory
  UnterminatedQuote
}

// ANCHOR_END: types

// ANCHOR: parse_row
pub fn parse_row(fields: List(String)) -> Result(Transaction, Problem) {
  case fields {
    [date_text, description, category, amount_text] -> {
      use date <- result.try(
        date.parse(date_text) |> result.replace_error(BadDate(date_text)),
      )
      use category <- result.try(case string.trim(category) {
        "" -> Error(MissingCategory)
        category -> Ok(category)
      })
      use amount <- result.try(
        money.parse(amount_text) |> result.replace_error(BadAmount(amount_text)),
      )
      Ok(Transaction(date:, description:, category:, amount:))
    }
    _ -> Error(WrongFieldCount(list.length(fields)))
  }
}

// ANCHOR_END: parse_row

// ANCHOR: parse_file
/// Parse a whole file. The first line is a header and is skipped, as are
/// blank lines. Good rows and bad rows are both returned, so the caller can
/// decide what to do about errors.
pub fn parse_file(text: String) -> #(List(Transaction), List(RowError)) {
  let results =
    text
    |> string.split("\n")
    |> list.index_map(fn(line, index) { #(index + 1, string.trim_end(line)) })
    |> list.drop(1)
    |> list.filter(fn(numbered) { numbered.1 != "" })
    |> list.map(parse_line)

  let transactions = list.filter_map(results, fn(r) { r })
  let errors =
    list.filter_map(results, fn(r) {
      case r {
        Ok(_) -> Error(Nil)
        Error(e) -> Ok(e)
      }
    })
  #(transactions, errors)
}

fn parse_line(numbered: #(Int, String)) -> Result(Transaction, RowError) {
  let #(line_number, line) = numbered
  {
    use fields <- result.try(
      csv.parse_line(line) |> result.replace_error(UnterminatedQuote),
    )
    parse_row(fields)
  }
  |> result.map_error(RowError(line_number, _))
}

// ANCHOR_END: parse_file

// ANCHOR: describe
pub fn describe(error: RowError) -> String {
  let problem = case error.problem {
    WrongFieldCount(found:) ->
      "expected 4 fields but found " <> int.to_string(found)
    BadDate(text:) -> "\"" <> text <> "\" is not a valid date"
    BadAmount(text:) -> "\"" <> text <> "\" is not a valid amount"
    MissingCategory -> "the category is empty"
    UnterminatedQuote -> "a quoted field is missing its closing quote"
  }
  "line " <> int.to_string(error.line) <> ": " <> problem
}
// ANCHOR_END: describe
