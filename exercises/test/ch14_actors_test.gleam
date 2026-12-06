import ch14_actors as ex
import gleam/erlang/process
import gleam/list

pub fn ex01_balance_test() {
  let account = ex.open_account(100)
  assert ex.balance(account) == 100
}

pub fn ex02_deposit_test() {
  let account = ex.open_account(100)
  assert ex.deposit(account, 50) == Ok(150)
  assert ex.deposit(account, 0) == Error("amount must be positive")
  assert ex.deposit(account, -5) == Error("amount must be positive")
  assert ex.balance(account) == 150
}

pub fn ex03_withdraw_test() {
  let account = ex.open_account(100)
  assert ex.withdraw(account, 30) == Ok(70)
  assert ex.withdraw(account, 71) == Error("insufficient funds")
  assert ex.withdraw(account, -1) == Error("amount must be positive")
  assert ex.withdraw(account, 70) == Ok(0)
  assert ex.balance(account) == 0

  // Twenty processes try to withdraw 10 each from 100 at the same time.
  // Exactly ten must succeed: the actor handles one message at a time.
  let account = ex.open_account(100)
  let results = process.new_subject()
  list.each(list.repeat(Nil, 20), fn(_) {
    process.spawn(fn() { process.send(results, ex.withdraw(account, 10)) })
  })
  let outcomes =
    list.map(list.repeat(Nil, 20), fn(_) {
      let assert Ok(outcome) = process.receive(results, 1000)
      outcome
    })
  assert list.count(outcomes, fn(o) { o != Error("insufficient funds") }) == 10
  assert ex.balance(account) == 0
}

pub fn ex04_submit_test() {
  let board = ex.start_leaderboard()
  ex.submit(board, "ana", 10)
  ex.submit(board, "ana", 30)
  ex.submit(board, "ana", 20)
  assert ex.top(board, 5) == [#("ana", 30)]
}

pub fn ex05_top_test() {
  let board = ex.start_leaderboard()
  ex.submit(board, "cy", 50)
  ex.submit(board, "ana", 70)
  ex.submit(board, "bo", 50)
  ex.submit(board, "di", 10)
  assert ex.top(board, 3) == [#("ana", 70), #("bo", 50), #("cy", 50)]
  assert ex.top(board, 0) == []
}
