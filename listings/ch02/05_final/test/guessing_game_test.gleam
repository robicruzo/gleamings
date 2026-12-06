// ANCHOR: all
import gleeunit
import guessing_game.{Correct, TooHigh, TooLow}

pub fn main() -> Nil {
  gleeunit.main()
}

pub fn parse_guess_accepts_numbers_test() {
  assert guessing_game.parse_guess("42") == Ok(42)
  assert guessing_game.parse_guess("  7 ") == Ok(7)
}

pub fn parse_guess_rejects_junk_test() {
  assert guessing_game.parse_guess("seven")
    == Error("Please type a whole number.")
  assert guessing_game.parse_guess("") == Error("Please type a whole number.")
}

pub fn parse_guess_rejects_out_of_range_test() {
  assert guessing_game.parse_guess("0")
    == Error("Your guess must be between 1 and 100.")
  assert guessing_game.parse_guess("101")
    == Error("Your guess must be between 1 and 100.")
}

pub fn judge_test() {
  assert guessing_game.judge(10, 50) == TooLow
  assert guessing_game.judge(90, 50) == TooHigh
  assert guessing_game.judge(50, 50) == Correct
}

pub fn victory_message_test() {
  assert guessing_game.victory_message(1)
    == "You got it first time! Are you psychic?"
  assert guessing_game.victory_message(6) == "You win! It took you 6 guesses."
}
// ANCHOR_END: all
