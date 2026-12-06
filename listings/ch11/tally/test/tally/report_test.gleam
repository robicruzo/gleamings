import gleam/list
import tally/date.{Date}
import tally/report.{Summary}
import tally/transaction.{Transaction}

fn sample() {
  [
    Transaction(Date(2026, 1, 2), "Salary", "income", 100_000),
    Transaction(Date(2026, 1, 5), "Groceries", "food", -5000),
    Transaction(Date(2026, 2, 1), "Rent", "housing", -50_000),
    Transaction(Date(2026, 1, 3), "Lunch", "food", -1200),
  ]
}

pub fn summarise_test() {
  assert report.summarise(sample())
    == Summary(count: 4, income: 100_000, spending: -56_200, by_category: [
      #("housing", -50_000),
      #("food", -6200),
      #("income", 100_000),
    ])
}

pub fn biggest_expenses_test() {
  let assert [first, second] = report.biggest_expenses(sample(), 2)
  assert first.description == "Rent"
  assert second.description == "Groceries"
}

pub fn in_month_test() {
  assert report.in_month(sample(), "2026-01")
    |> list.map(fn(t) { t.description })
    == ["Salary", "Lunch", "Groceries"]
}
