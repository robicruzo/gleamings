import ch02_guessing_game as ex

pub fn ex01_distance_hint_test() {
  assert ex.distance_hint(50, 51) == "Boiling!"
  assert ex.distance_hint(53, 51) == "Boiling!"
  assert ex.distance_hint(41, 51) == "Warm"
  assert ex.distance_hint(61, 51) == "Warm"
  assert ex.distance_hint(1, 51) == "Cold"
  assert ex.distance_hint(100, 51) == "Cold"
}

pub fn ex02_parse_yes_no_test() {
  assert ex.parse_yes_no("y") == Ok(True)
  assert ex.parse_yes_no("  YES ") == Ok(True)
  assert ex.parse_yes_no("No") == Ok(False)
  assert ex.parse_yes_no("n") == Ok(False)
  assert ex.parse_yes_no("maybe") == Error(Nil)
  assert ex.parse_yes_no("") == Error(Nil)
}

pub fn ex03_attempts_left_test() {
  assert ex.attempts_left(max: 5, used: 2) == "3 guesses left"
  assert ex.attempts_left(max: 5, used: 4) == "1 guess left"
  assert ex.attempts_left(max: 5, used: 5) == "No guesses left"
  assert ex.attempts_left(max: 5, used: 9) == "No guesses left"
}
