//// Chapter 10 exercises: Testing Like You Mean It
////
//// These are classic TDD "katas". The tests in test/ch10_testing_test.gleam
//// are the spec. Work through them one assertion at a time: make one pass,
//// run ./gleamings 10, make the next pass.
////
//// When you're done, add your own tests for edge cases the given tests
//// don't cover, in a new file such as test/my_ch10_test.gleam, and run them
//// with `gleam test` from the exercises folder.

import gleam/int
import gleam/list
import gleam/string

/// Exercise 10.1
/// A year is a leap year if it is divisible by 4, except century years,
/// which must be divisible by 400. (1900 was not a leap year; 2000 was.)
///
pub fn is_leap_year(year: Int) -> Bool {
  // SOLUTION 10.1: case year % 400, year % 100, year % 4 { ... }
  case year % 400, year % 100, year % 4 {
    0, _, _ -> True
    _, 0, _ -> False
    _, _, 0 -> True
    _, _, _ -> False
  }
  // END
}

/// Exercise 10.2
/// Wrap text into lines no longer than `width`, breaking only at spaces.
/// A single word longer than `width` goes on a line of its own.
/// Runs of spaces count as one break.
///
///     wrap("the quick brown fox", 10) == ["the quick", "brown fox"]
///
pub fn wrap(text: String, width: Int) -> List(String) {
  // SOLUTION 10.2: split into words, fold them into lines, reverse at the end
  let words =
    text
    |> string.split(" ")
    |> list.filter(fn(word) { word != "" })
  case words {
    [] -> []
    [first, ..rest] -> {
      let #(current, done) =
        list.fold(rest, #(first, []), fn(state, word) {
          let #(current, done) = state
          case string.length(current) + 1 + string.length(word) <= width {
            True -> #(current <> " " <> word, done)
            False -> #(word, [current, ..done])
          }
        })
      list.reverse([current, ..done])
    }
  }
  // END
}

/// Exercise 10.3
/// Parse a duration like "1h30m15s" into a number of seconds.
/// Units are h, m, and s; each is optional but they must appear in that
/// order; at least one must be present. Anything else is Error(Nil).
///
///     parse_duration("1h30m") == Ok(5400)
///     parse_duration("45s") == Ok(45)
///     parse_duration("1x") == Error(Nil)
///     parse_duration("") == Error(Nil)
///
pub fn parse_duration(text: String) -> Result(Int, Nil) {
  // SOLUTION 10.3: walk the graphemes collecting digits; on h/m/s, check the order and add
  case text {
    "" -> Error(Nil)
    _ -> duration_loop(string.to_graphemes(text), "", 0, 0)
  }
  // END
}

// SOLUTION 10.3: (helper)
fn duration_loop(
  chars: List(String),
  digits: String,
  rank: Int,
  total: Int,
) -> Result(Int, Nil) {
  case chars, digits {
    [], "" -> Ok(total)
    [], _ -> Error(Nil)
    [unit, ..rest], _ if unit == "h" || unit == "m" || unit == "s" -> {
      let #(unit_rank, seconds) = case unit {
        "h" -> #(1, 3600)
        "m" -> #(2, 60)
        _ -> #(3, 1)
      }
      case int.parse(digits) {
        Ok(n) if unit_rank > rank ->
          duration_loop(rest, "", unit_rank, total + n * seconds)
        _ -> Error(Nil)
      }
    }
    [char, ..rest], _ ->
      case int.parse(char) {
        Ok(_) -> duration_loop(rest, digits <> char, rank, total)
        Error(Nil) -> Error(Nil)
      }
  }
}

// END

/// Exercise 10.4
/// Score a complete game of ten-pin bowling, given every roll in order.
///   - a frame is two rolls; its score is the pins knocked down
///   - a spare (10 pins in a frame's two rolls) scores 10 plus the next roll
///   - a strike (10 pins on the first roll) scores 10 plus the next two rolls
///     and ends the frame immediately
///   - the tenth frame gets bonus rolls if needed; they only count as bonus
///
///     bowling_score(list.repeat(0, 20)) == 0
///     bowling_score(list.repeat(10, 12)) == 300
///
/// You may assume the input is a valid, complete game.
///
pub fn bowling_score(rolls: List(Int)) -> Int {
  // SOLUTION 10.4: a recursive helper that counts frames (stop after 10)
  score_frames(rolls, 1)
  // END
}

// SOLUTION 10.4: (helper)
fn score_frames(rolls: List(Int), frame: Int) -> Int {
  case frame > 10, rolls {
    True, _ -> 0
    _, [10, a, b, ..] ->
      10 + a + b + score_frames(list.drop(rolls, 1), frame + 1)
    _, [x, y, z, ..rest] if x + y == 10 ->
      10 + z + score_frames([z, ..rest], frame + 1)
    _, [x, y, ..rest] -> x + y + score_frames(rest, frame + 1)
    _, _ -> 0
  }
}
// END
