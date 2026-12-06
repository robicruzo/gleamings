import tally/date.{Date}
import tally/transaction.{
  BadAmount, BadDate, MissingCategory, RowError, Transaction, UnterminatedQuote,
  WrongFieldCount,
}

pub fn parse_file_test() {
  let csv =
    "date,description,category,amount
2026-01-02,Salary,income,3200.00

2026-01-03,\"Coffee, large\",food,-4.50
2026-02-30,Oops,food,-1
2026-03-01,Book,fun,twelve
2026-03-02,Thing,,-1
2026-03-03,Too,many,fields,here
2026-03-04,\"Broken,food,-1"
  let #(transactions, errors) = transaction.parse_file(csv)
  assert transactions
    == [
      Transaction(Date(2026, 1, 2), "Salary", "income", 320_000),
      Transaction(Date(2026, 1, 3), "Coffee, large", "food", -450),
    ]
  assert errors
    == [
      RowError(5, BadDate("2026-02-30")),
      RowError(6, BadAmount("twelve")),
      RowError(7, MissingCategory),
      RowError(8, WrongFieldCount(5)),
      RowError(9, UnterminatedQuote),
    ]
}

pub fn describe_test() {
  assert transaction.describe(RowError(6, BadAmount("twelve")))
    == "line 6: \"twelve\" is not a valid amount"
}
