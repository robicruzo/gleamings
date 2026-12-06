import gleam/bool
import gleam/io
import gleam/list

// ANCHOR: use_general
pub fn with_logging(label: String, work: fn() -> a) -> a {
  io.println("start " <> label)
  let value = work()
  io.println("end " <> label)
  value
}

pub fn callback_style() -> Int {
  with_logging("sum", fn() { 1 + 2 })
}

pub fn use_style() -> Int {
  use <- with_logging("sum")
  1 + 2
}

// ANCHOR_END: use_general

// ANCHOR: use_list
pub fn pairs() -> List(#(Int, String)) {
  use number <- list.flat_map([1, 2])
  use letter <- list.map(["a", "b"])
  #(number, letter)
}

// ANCHOR_END: use_list

// ANCHOR: guard
pub fn withdraw(balance: Int, amount: Int) -> Result(Int, String) {
  use <- bool.guard(when: amount <= 0, return: Error("amount must be positive"))
  use <- bool.guard(when: amount > balance, return: Error("insufficient funds"))
  Ok(balance - amount)
}
// ANCHOR_END: guard
