// ANCHOR: all
import argv
import gleam/io
import gleam/list
import simplifile
import tally/cli.{type Command, Help, Month, Summary, Top}
import tally/report
import tally/transaction.{type Transaction}

pub fn main() -> Nil {
  case cli.parse(argv.load().arguments) {
    Error(message) -> fail(message)
    Ok(Help) -> io.println(cli.usage)
    Ok(command) -> run(command)
  }
}

fn run(command: Command) -> Nil {
  let path = case command {
    Summary(path:) | Top(path:, ..) | Month(path:, ..) -> path
    Help -> ""
  }
  case simplifile.read(path) {
    Error(error) ->
      fail("Couldn't read " <> path <> ": " <> simplifile.describe_error(error))
    Ok(text) -> {
      let #(transactions, errors) = transaction.parse_file(text)
      list.each(errors, fn(error) {
        io.println_error("warning: " <> transaction.describe(error))
      })
      io.println(execute(command, transactions))
    }
  }
}

// ANCHOR: execute
/// The pure heart of the program: what to print for a command.
pub fn execute(command: Command, transactions: List(Transaction)) -> String {
  case command {
    Summary(..) -> transactions |> report.summarise |> report.render_summary
    Top(count:, ..) ->
      transactions
      |> report.biggest_expenses(count)
      |> report.render_transactions
    Month(month:, ..) ->
      case report.in_month(transactions, month) {
        [] -> "No transactions in " <> month
        found -> report.render_transactions(found)
      }
    Help -> cli.usage
  }
}

// ANCHOR_END: execute

fn fail(message: String) -> Nil {
  io.println_error(message)
  halt(1)
}

@external(erlang, "erlang", "halt")
fn halt(status: Int) -> Nil
// ANCHOR_END: all
