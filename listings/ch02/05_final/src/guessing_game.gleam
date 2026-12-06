// ANCHOR: all
import gleam/int
import gleam/io
import gleam/order
import gleam/string
import input

// ANCHOR: core
/// What the game says about a guess.
pub type Verdict {
  TooLow
  TooHigh
  Correct
}

/// Turn the player's raw input into a guess between 1 and 100.
pub fn parse_guess(text: String) -> Result(Int, String) {
  case int.parse(string.trim(text)) {
    Error(Nil) -> Error("Please type a whole number.")
    Ok(n) if n < 1 || n > 100 -> Error("Your guess must be between 1 and 100.")
    Ok(n) -> Ok(n)
  }
}

/// Compare a guess with the secret number.
pub fn judge(guess: Int, secret: Int) -> Verdict {
  case int.compare(guess, secret) {
    order.Lt -> TooLow
    order.Gt -> TooHigh
    order.Eq -> Correct
  }
}

/// The message to show after a game is won.
pub fn victory_message(attempts: Int) -> String {
  case attempts {
    1 -> "You got it first time! Are you psychic?"
    n -> "You win! It took you " <> int.to_string(n) <> " guesses."
  }
}

// ANCHOR_END: core

// ANCHOR: shell
pub fn main() -> Nil {
  io.println("Guess the number between 1 and 100!")
  let secret = int.random(100) + 1
  play(secret, 1)
}

fn play(secret: Int, attempt: Int) -> Nil {
  case input.input(prompt: "Guess #" <> int.to_string(attempt) <> ": ") {
    Error(Nil) ->
      io.println(
        "\nNo more input. The number was " <> int.to_string(secret) <> ".",
      )
    Ok(text) ->
      case parse_guess(text) {
        Error(message) -> {
          io.println(message)
          play(secret, attempt)
        }
        Ok(guess) ->
          case judge(guess, secret) {
            TooLow -> {
              io.println("Too small!")
              play(secret, attempt + 1)
            }
            TooHigh -> {
              io.println("Too big!")
              play(secret, attempt + 1)
            }
            Correct -> io.println(victory_message(attempt))
          }
      }
  }
}
// ANCHOR_END: shell
// ANCHOR_END: all
