//// Chapter 2 exercises: extending the guessing game
////
//// These are small pieces you could drop into the guessing game from
//// Chapter 2. A couple of them use features the next chapters explain
//// properly (guards, alternative patterns); the hints show you the syntax.

import gleam/int
import gleam/string

/// Exercise 2.1
/// Give a hot/cold hint based on how far the guess is from the secret.
///
///   - within 2 (either side)  -> "Boiling!"
///   - within 10               -> "Warm"
///   - anything further        -> "Cold"
///
/// Hint: `int.absolute_value` and guards: `d if d <= 2 -> ...`
///
pub fn distance_hint(guess: Int, secret: Int) -> String {
  // SOLUTION 2.1: compute the distance, then case on it with guards
  case int.absolute_value(guess - secret) {
    d if d <= 2 -> "Boiling!"
    d if d <= 10 -> "Warm"
    _ -> "Cold"
  }
  // END
}

/// Exercise 2.2
/// Understand a yes/no answer, ignoring case and surrounding spaces.
/// "y", "yes" mean True; "n", "no" mean False; anything else is an error.
///
///     parse_yes_no("  YES ") == Ok(True)
///     parse_yes_no("maybe") == Error(Nil)
///
/// Hint: a case branch can match several strings: `"y" | "yes" -> ...`
///
pub fn parse_yes_no(answer: String) -> Result(Bool, Nil) {
  // SOLUTION 2.2: trim and lowercase, then case with alternative patterns
  case string.lowercase(string.trim(answer)) {
    "y" | "yes" -> Ok(True)
    "n" | "no" -> Ok(False)
    _ -> Error(Nil)
  }
  // END
}

/// Exercise 2.3
/// Tell the player how many guesses they have left.
///
///     attempts_left(max: 5, used: 2) == "3 guesses left"
///     attempts_left(max: 5, used: 4) == "1 guess left"
///     attempts_left(max: 5, used: 5) == "No guesses left"
///     attempts_left(max: 5, used: 9) == "No guesses left"
///
pub fn attempts_left(max max: Int, used used: Int) -> String {
  // SOLUTION 2.3: subtract, then case on the result (watch out for negatives)
  case max - used {
    1 -> "1 guess left"
    n if n <= 0 -> "No guesses left"
    n -> int.to_string(n) <> " guesses left"
  }
  // END
}
