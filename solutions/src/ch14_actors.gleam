//// Chapter 14 exercises: Actors
////
//// Two actors with their message types and public APIs already written.
//// Your job is the part that matters: how each actor handles each message.
//// Each `case` branch in the message handlers is one exercise.
////
//// If a test says the actor "crashed" with "not written yet", the actor hit
//// a `todo` while handling a message: actors are linked to whoever started
//// them, so the test crashes too.

import gleam/dict.{type Dict}
import gleam/erlang/process.{type Subject}
import gleam/int
import gleam/list
import gleam/order
import gleam/otp/actor
import gleam/string

// ---------------------------------------------------------------------------
// A bank account
// ---------------------------------------------------------------------------

pub type AccountMessage {
  Balance(reply_to: Subject(Int))
  Deposit(amount: Int, reply_to: Subject(Result(Int, String)))
  Withdraw(amount: Int, reply_to: Subject(Result(Int, String)))
}

pub fn open_account(initial_balance: Int) -> Subject(AccountMessage) {
  let assert Ok(started) =
    actor.new(initial_balance)
    |> actor.on_message(handle_account)
    |> actor.start
  started.data
}

pub fn balance(account: Subject(AccountMessage)) -> Int {
  actor.call(account, waiting: 1000, sending: Balance)
}

pub fn deposit(
  account: Subject(AccountMessage),
  amount: Int,
) -> Result(Int, String) {
  actor.call(account, waiting: 1000, sending: Deposit(amount, _))
}

pub fn withdraw(
  account: Subject(AccountMessage),
  amount: Int,
) -> Result(Int, String) {
  actor.call(account, waiting: 1000, sending: Withdraw(amount, _))
}

fn handle_account(
  balance: Int,
  message: AccountMessage,
) -> actor.Next(Int, AccountMessage) {
  case message {
    // Exercise 14.1
    // Reply with the current balance; the balance doesn't change.
    Balance(reply_to:) -> {
      // SOLUTION 14.1: process.send(reply_to, balance), then actor.continue(balance)
      process.send(reply_to, balance)
      actor.continue(balance)
      // END
    }

    // Exercise 14.2
    // Deposits must be positive: reply Error("amount must be positive")
    // otherwise. On success, reply Ok(new_balance) and keep the new balance.
    Deposit(amount:, reply_to:) -> {
      // SOLUTION 14.2: case amount > 0 { ... } sending Ok(new) or Error(...)
      case amount > 0 {
        True -> {
          process.send(reply_to, Ok(balance + amount))
          actor.continue(balance + amount)
        }
        False -> {
          process.send(reply_to, Error("amount must be positive"))
          actor.continue(balance)
        }
      }
      // END
    }

    // Exercise 14.3
    // Withdrawals must be positive (same error as deposits) and can't take
    // the balance below zero: reply Error("insufficient funds") if they would.
    Withdraw(amount:, reply_to:) -> {
      // SOLUTION 14.3: two checks, then Ok(balance - amount)
      case amount > 0, amount <= balance {
        False, _ -> {
          process.send(reply_to, Error("amount must be positive"))
          actor.continue(balance)
        }
        True, False -> {
          process.send(reply_to, Error("insufficient funds"))
          actor.continue(balance)
        }
        True, True -> {
          process.send(reply_to, Ok(balance - amount))
          actor.continue(balance - amount)
        }
      }
      // END
    }
  }
}

// ---------------------------------------------------------------------------
// A leaderboard
// ---------------------------------------------------------------------------

pub type BoardMessage {
  Submit(player: String, score: Int)
  Top(count: Int, reply_to: Subject(List(#(String, Int))))
}

pub fn start_leaderboard() -> Subject(BoardMessage) {
  let assert Ok(started) =
    actor.new(dict.new())
    |> actor.on_message(handle_board)
    |> actor.start
  started.data
}

pub fn submit(board: Subject(BoardMessage), player: String, score: Int) -> Nil {
  actor.send(board, Submit(player, score))
}

pub fn top(board: Subject(BoardMessage), count: Int) -> List(#(String, Int)) {
  actor.call(board, waiting: 1000, sending: Top(count, _))
}

fn handle_board(
  best: Dict(String, Int),
  message: BoardMessage,
) -> actor.Next(Dict(String, Int), BoardMessage) {
  case message {
    // Exercise 14.4
    // Record the score, but only keep each player's BEST score.
    Submit(player:, score:) -> {
      // SOLUTION 14.4: dict.get the old best; insert only if new score is higher (or no old score)
      case dict.get(best, player) {
        Ok(old) if old >= score -> actor.continue(best)
        _ -> actor.continue(dict.insert(best, player, score))
      }
      // END
    }

    // Exercise 14.5
    // Reply with the `count` best players as #(player, score), highest
    // score first; break ties alphabetically by player name.
    Top(count:, reply_to:) -> {
      // SOLUTION 14.5: dict.to_list, sort (score desc, name asc), list.take
      let ranked =
        best
        |> dict.to_list
        |> list.sort(fn(a, b) {
          int.compare(b.1, a.1)
          |> order.break_tie(string.compare(a.0, b.0))
        })
        |> list.take(count)
      process.send(reply_to, ranked)
      actor.continue(best)
      // END
    }
  }
}
