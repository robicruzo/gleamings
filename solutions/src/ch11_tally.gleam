//// Chapter 11 exercises: tools that read the world
////
//// These are the kinds of small parsers and formatters every command-line
//// tool needs. Keep them pure: text in, values (or errors) out.

import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/result
import gleam/string

/// Exercise 11.1
/// Parse one line of a config file: `key = value`. Trim spaces around both.
/// A line without `=`, or with an empty key, is an error.
///
///     parse_setting("name = Ada") == Ok(#("name", "Ada"))
///     parse_setting("port=8080") == Ok(#("port", "8080"))
///     parse_setting("nonsense") == Error(Nil)
///     parse_setting(" = x") == Error(Nil)
///
pub fn parse_setting(line: String) -> Result(#(String, String), Nil) {
  // SOLUTION 11.1: string.split_once(line, "="), then trim both sides and reject an empty key
  use #(key, value) <- result.try(string.split_once(line, "="))
  case string.trim(key) {
    "" -> Error(Nil)
    key -> Ok(#(key, string.trim(value)))
  }
  // END
}

/// Exercise 11.2
/// Parse a whole config file into a Dict. Skip blank lines and lines whose
/// first non-space character is `#`. Stop at the first bad line with an
/// error naming its line number (counting from 1).
///
///     parse_config("# comment\nname = Ada\n\nport = 80")
///       == Ok(dict.from_list([#("name", "Ada"), #("port", "80")]))
///     parse_config("name = Ada\noops") == Error("line 2: expected key = value")
///
pub fn parse_config(text: String) -> Result(Dict(String, String), String) {
  // SOLUTION 11.2: split lines, number them with list.index_map, filter, then list.try_fold into a dict
  text
  |> string.split("\n")
  |> list.index_map(fn(line, index) { #(index + 1, string.trim(line)) })
  |> list.filter(fn(numbered) {
    numbered.1 != "" && !string.starts_with(numbered.1, "#")
  })
  |> list.try_fold(dict.new(), fn(settings, numbered) {
    let #(number, line) = numbered
    case parse_setting(line) {
      Ok(#(key, value)) -> Ok(dict.insert(settings, key, value))
      Error(Nil) ->
        Error("line " <> int.to_string(number) <> ": expected key = value")
    }
  })
  // END
}

/// Exercise 11.3
/// Given #(category, amount) pairs, return the average amount per category
/// (rounded down with integer division), sorted by category name.
///
///     average_by_category([#("food", 10), #("fun", 5), #("food", 21)])
///       == [#("food", 15), #("fun", 5)]
///
pub fn average_by_category(
  pairs: List(#(String, Int)),
) -> List(#(String, Int)) {
  // SOLUTION 11.3: list.group, dict.map_values to the average, dict.to_list, sort
  pairs
  |> list.group(by: fn(pair) { pair.0 })
  |> dict.map_values(fn(_category, group) {
    let total = group |> list.map(fn(pair) { pair.1 }) |> int.sum
    total / list.length(group)
  })
  |> dict.to_list
  |> list.sort(by: fn(a, b) { string.compare(a.0, b.0) })
  // END
}

pub type Options {
  Options(file: String, verbose: Bool, limit: Option(Int))
}

/// Exercise 11.4
/// Parse command-line arguments for a tool that takes:
///   - exactly one file name (any argument not starting with "--")
///   - an optional `--verbose` flag
///   - an optional `--limit N` where N is a whole number
/// Flags and the file can come in any order.
///
/// Errors (exact text matters, the tests check it):
///   "missing file"            no file given
///   "too many files"          more than one file given
///   "--limit needs a number"  --limit at the end, or followed by a non-number
///   "unknown flag: --x"       any other argument starting with "--"
///
/// Hint: a recursive helper that walks the list, carrying the Options built
/// so far (with `file: ""` meaning "not seen yet").
///
pub fn parse_options(args: List(String)) -> Result(Options, String) {
  // SOLUTION 11.4: recurse over args with an accumulator Options(file: "", verbose: False, limit: None)
  use options <- result.try(options_loop(
    args,
    Options(file: "", verbose: False, limit: None),
  ))
  case options.file {
    "" -> Error("missing file")
    _ -> Ok(options)
  }
  // END
}

// SOLUTION 11.4: (helper)
fn options_loop(
  args: List(String),
  options: Options,
) -> Result(Options, String) {
  case args {
    [] -> Ok(options)
    ["--verbose", ..rest] ->
      options_loop(rest, Options(..options, verbose: True))
    ["--limit", n, ..rest] ->
      case int.parse(n) {
        Ok(n) -> options_loop(rest, Options(..options, limit: Some(n)))
        Error(Nil) -> Error("--limit needs a number")
      }
    ["--limit"] -> Error("--limit needs a number")
    ["--" <> flag, ..] -> Error("unknown flag: --" <> flag)
    [file, ..rest] ->
      case options.file {
        "" -> options_loop(rest, Options(..options, file:))
        _ -> Error("too many files")
      }
  }
}

// END

/// Exercise 11.5
/// Lay out rows of cells as an aligned text table. Each column is as wide as
/// its widest cell; cells are padded on the right and separated by two
/// spaces; trailing spaces are removed from each line; lines are joined
/// with "\n". You may assume every row has the same number of cells.
///
///     format_table([["name", "qty"], ["apple", "3"], ["kiwi", "12"]])
///       == "name   qty\napple  3\nkiwi   12"
///
/// Hint: `list.transpose` turns rows into columns.
///
pub fn format_table(rows: List(List(String))) -> String {
  // SOLUTION 11.5: column widths via list.transpose, then pad each cell and join
  let widths =
    rows
    |> list.transpose
    |> list.map(fn(column) {
      column |> list.map(string.length) |> list.fold(0, int.max)
    })
  rows
  |> list.map(fn(row) {
    list.map2(row, widths, fn(cell, width) { string.pad_end(cell, width, " ") })
    |> string.join("  ")
    |> string.trim_end
  })
  |> string.join("\n")
  // END
}
