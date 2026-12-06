//// Summaries and tables. Everything here is pure: transactions in, text out.

import gleam/dict
import gleam/int
import gleam/list
import gleam/string
import tally/date
import tally/money
import tally/transaction.{type Transaction}

// ANCHOR: summary
pub type Summary {
  Summary(
    count: Int,
    income: Int,
    spending: Int,
    by_category: List(#(String, Int)),
  )
}

pub fn summarise(transactions: List(Transaction)) -> Summary {
  let amounts = list.map(transactions, fn(t) { t.amount })
  let by_category =
    transactions
    |> list.group(by: fn(t) { t.category })
    |> dict.map_values(fn(_category, ts) {
      ts |> list.map(fn(t) { t.amount }) |> int.sum
    })
    |> dict.to_list
    |> list.sort(by: fn(a, b) { int.compare(a.1, b.1) })

  Summary(
    count: list.length(transactions),
    income: amounts |> list.filter(fn(a) { a > 0 }) |> int.sum,
    spending: amounts |> list.filter(fn(a) { a < 0 }) |> int.sum,
    by_category:,
  )
}

// ANCHOR_END: summary

// ANCHOR: queries
pub fn biggest_expenses(
  transactions: List(Transaction),
  count: Int,
) -> List(Transaction) {
  transactions
  |> list.filter(fn(t) { t.amount < 0 })
  |> list.sort(by: fn(a, b) { int.compare(a.amount, b.amount) })
  |> list.take(count)
}

pub fn in_month(
  transactions: List(Transaction),
  month: String,
) -> List(Transaction) {
  transactions
  |> list.filter(fn(t) { date.month_key(t.date) == month })
  |> list.sort(by: fn(a, b) { date.compare(a.date, b.date) })
}

// ANCHOR_END: queries

// ANCHOR: render
pub fn render_summary(summary: Summary) -> String {
  let rows = list.map(summary.by_category, fn(pair) { row(pair.0, pair.1) })
  [int.to_string(summary.count) <> " transactions", "", ..rows]
  |> list.append([
    string.repeat("-", 26),
    row("income", summary.income),
    row("spending", summary.spending),
    row("net", summary.income + summary.spending),
  ])
  |> string.join("\n")
}

pub fn render_transactions(transactions: List(Transaction)) -> String {
  transactions
  |> list.map(fn(t) {
    date.to_string(t.date)
    <> "  "
    <> string.pad_end(t.description, 18, " ")
    <> string.pad_start(money.format(t.amount), 10, " ")
  })
  |> string.join("\n")
}

fn row(label: String, cents: Int) -> String {
  string.pad_end(label, 14, " ")
  <> string.pad_start(money.format(cents), 12, " ")
}
// ANCHOR_END: render
