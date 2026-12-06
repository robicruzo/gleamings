//// Chapter 0 exercises: The Small Stuff
////
//// Replace each `todo` with an implementation. The `///` comment above each
//// function says what it should do, and the tests in
//// test/ch00_small_stuff_test.gleam show exact inputs and outputs.

import gleam/int
import gleam/list
import gleam/string

/// Exercise 0.1
/// How many seconds are there in `hours` hours?
///
///     seconds_in_hours(2) == 7200
///
pub fn seconds_in_hours(hours: Int) -> Int {
  // SOLUTION 0.1: multiply hours by the number of seconds in an hour
  hours * 60 * 60
  // END
}

/// Exercise 0.2
/// The average of two floats. Remember: floats have their own operators.
///
///     average(1.0, 2.0) == 1.5
///
pub fn average(a: Float, b: Float) -> Float {
  // SOLUTION 0.2: Float arithmetic uses +. and /.
  { a +. b } /. 2.0
  // END
}

/// Exercise 0.3
/// Convert a temperature from Celsius to Fahrenheit: F = C × 9/5 + 32.
///
///     celsius_to_fahrenheit(100.0) == 212.0
///
pub fn celsius_to_fahrenheit(celsius: Float) -> Float {
  // SOLUTION 0.3: C × 9/5 + 32, using float operators
  celsius *. 9.0 /. 5.0 +. 32.0
  // END
}

/// Exercise 0.4
/// Average of a list of Ints, rounded down, as an Int.
/// You will need `int.sum` and `list.length`.
/// An empty list has an average of 0. (What does `0 / 0` give in Gleam?)
///
///     mean([1, 2, 3, 4]) == 2
///
pub fn mean(numbers: List(Int)) -> Int {
  // SOLUTION 0.4: int.sum divided by list.length
  int.sum(numbers) / list.length(numbers)
  // END
}

/// Exercise 0.5
/// Build a greeting with `<>`.
///
///     greet("Lucy") == "Hello, Lucy!"
///
pub fn greet(name: String) -> String {
  // SOLUTION 0.5: join strings with <>
  "Hello, " <> name <> "!"
  // END
}

/// Exercise 0.6
/// Turn "  hello there  " into "HELLO THERE!".
/// Trim the whitespace, uppercase it, then add an exclamation mark.
/// Try writing it with the pipe operator `|>`.
///
pub fn shout(text: String) -> String {
  // SOLUTION 0.6: string.trim, then string.uppercase, then <> "!"
  text
  |> string.trim
  |> string.uppercase
  |> string.append("!")
  // END
}

/// Exercise 0.7
/// Swap the two elements of a pair.
///
///     swap(#(1, "one")) == #("one", 1)
///
pub fn swap(pair: #(a, b)) -> #(b, a) {
  // SOLUTION 0.7: access tuple elements with .0 and .1
  #(pair.1, pair.0)
  // END
}

/// Exercise 0.8
/// Describe a count of items in plain English.
///
///     describe_count(0) == "none"
///     describe_count(1) == "one"
///     describe_count(2) == "a couple"
///     describe_count(57) == "many"
///
pub fn describe_count(count: Int) -> String {
  // SOLUTION 0.8: a case expression with literal patterns and a catch-all _
  case count {
    0 -> "none"
    1 -> "one"
    2 -> "a couple"
    _ -> "many"
  }
  // END
}

/// Exercise 0.9
/// Add up the squares of every number in the list.
/// Use `list.map` and `int.sum` joined with a pipe.
///
///     sum_of_squares([1, 2, 3]) == 14
///
pub fn sum_of_squares(numbers: List(Int)) -> Int {
  // SOLUTION 0.9: map each number to its square, then sum
  numbers
  |> list.map(fn(n) { n * n })
  |> int.sum
  // END
}

/// Exercise 0.10
/// Put a new item at the front of a list using the `[x, ..list]` syntax.
///
///     push_front([2, 3], 1) == [1, 2, 3]
///
pub fn push_front(items: List(Int), item: Int) -> List(Int) {
  // SOLUTION 0.10: [new, ..existing] builds a new list
  [item, ..items]
  // END
}
