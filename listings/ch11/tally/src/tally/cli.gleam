//// Understanding the command line.

import gleam/int

// ANCHOR: cli
pub type Command {
  Summary(path: String)
  Top(path: String, count: Int)
  Month(path: String, month: String)
  Help
}

pub const usage =
  "tally: summarise a CSV file of transactions

Usage:
  tally summary <file>          totals by category
  tally top <file> [count]      the biggest expenses (default 5)
  tally month <file> <YYYY-MM>  every transaction in one month
  tally help                    show this message"

pub fn parse(arguments: List(String)) -> Result(Command, String) {
  case arguments {
    ["summary", path] -> Ok(Summary(path))
    ["top", path] -> Ok(Top(path, 5))
    ["top", path, count] ->
      case int.parse(count) {
        Ok(n) if n > 0 -> Ok(Top(path, n))
        _ -> Error("The count must be a positive whole number, not " <> count)
      }
    ["month", path, month] -> Ok(Month(path, month))
    [] | ["help"] | ["--help"] | ["-h"] -> Ok(Help)
    _ -> Error("I don't understand that command.\n\n" <> usage)
  }
}
// ANCHOR_END: cli
