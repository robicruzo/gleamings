import gleeunit
import tally
import tally/cli
import tally/transaction

pub fn main() -> Nil {
  gleeunit.main()
}

// ANCHOR: cli_tests
pub fn parse_commands_test() {
  assert cli.parse(["summary", "x.csv"]) == Ok(cli.Summary("x.csv"))
  assert cli.parse(["top", "x.csv"]) == Ok(cli.Top("x.csv", 5))
  assert cli.parse(["top", "x.csv", "3"]) == Ok(cli.Top("x.csv", 3))
  assert cli.parse([]) == Ok(cli.Help)
}

pub fn reject_bad_commands_test() {
  assert cli.parse(["top", "x.csv", "-1"])
    == Error("The count must be a positive whole number, not -1")
  let assert Error(_) = cli.parse(["dance"])
}

// ANCHOR_END: cli_tests

// ANCHOR: execute_test
pub fn execute_month_test() {
  let csv =
    "date,description,category,amount
2026-03-01,Lunch,food,-12.00
2026-04-01,Dinner,food,-30.00"
  let #(transactions, errors) = transaction.parse_file(csv)
  assert errors == []
  assert tally.execute(cli.Month("any.csv", "2026-03"), transactions)
    == "2026-03-01  Lunch                 -12.00"
  assert tally.execute(cli.Month("any.csv", "2026-05"), transactions)
    == "No transactions in 2026-05"
}
// ANCHOR_END: execute_test
