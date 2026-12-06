//// Chapter 4 exercises: Functions Are Values

import gleam/int
import gleam/list
import gleam/string

/// Exercise 4.1
/// Call `f` on `x`, then call `f` again on the result, three times in total.
///
///     apply_three_times(fn(x) { x + 1 }, 0) == 3
///
pub fn apply_three_times(f: fn(a) -> a, x: a) -> a {
  // SOLUTION 4.1: f(f(f(x)))
  f(f(f(x)))
  // END
}

/// Exercise 4.2
/// Return a function that adds `n` to whatever it is given.
///
///     let add5 = make_adder(5)
///     add5(10) == 15
///
pub fn make_adder(n: Int) -> fn(Int) -> Int {
  // SOLUTION 4.2: return an anonymous function that captures n
  fn(x) { x + n }
  // END
}

/// Exercise 4.3
/// Compose two functions: the result runs `first`, then `second`.
///
///     let shout = compose(string.trim, string.uppercase)
///     shout("  hi ") == "HI"
///
pub fn compose(first: fn(a) -> b, second: fn(b) -> c) -> fn(a) -> c {
  // SOLUTION 4.3: fn(x) { second(first(x)) }
  fn(x) { second(first(x)) }
  // END
}

/// Exercise 4.4
/// Turn a title into a URL slug with a pipeline:
/// trim, lowercase, then replace every space with a dash.
///
///     slugify("  Hello World Again ") == "hello-world-again"
///
pub fn slugify(title: String) -> String {
  // SOLUTION 4.4: title |> string.trim |> string.lowercase |> string.replace(" ", "-")
  title
  |> string.trim
  |> string.lowercase
  |> string.replace(" ", "-")
  // END
}

/// Exercise 4.5
/// Apply every function in `steps`, in order, to `value`.
///
///     apply_all([int.add(_, 1), int.multiply(_, 10)], 2) == 30
///
/// Hint: `list.fold(steps, value, fn(acc, step) { ... })`
///
pub fn apply_all(steps: List(fn(a) -> a), value: a) -> a {
  // SOLUTION 4.5: list.fold, calling each step on the accumulator
  list.fold(steps, value, fn(acc, step) { step(acc) })
  // END
}

/// Exercise 4.6
/// Count the words that satisfy `predicate`.
///
///     count_where(["a", "bb", "ccc"], fn(w) { string.length(w) > 1 }) == 2
///
pub fn count_where(words: List(String), predicate: fn(String) -> Bool) -> Int {
  // SOLUTION 4.6: list.filter then list.length (or list.count)
  words
  |> list.filter(predicate)
  |> list.length
  // END
}

/// Exercise 4.7
/// Keep `value` within the bounds. The labels are already defined for you;
/// the tests call this with the labels in different orders.
///
///     clamp(15, min: 0, max: 10) == 10
///     clamp(max: 10, min: 0, value: -3) == 0
///
pub fn clamp(value value: Int, min low: Int, max high: Int) -> Int {
  // SOLUTION 4.7: int.max and int.min, or a case with guards
  value
  |> int.max(low)
  |> int.min(high)
  // END
}

/// Exercise 4.8
/// Add tax to a list of prices in cents, rounding down.
///
///     add_tax([100, 250], percent: 20) == [120, 300]
///
/// A helper, `with_tax`, is already written below. Use it with a function
/// capture: `with_tax(_, percent)` is a function of one argument.
///
pub fn add_tax(prices: List(Int), percent percent: Int) -> List(Int) {
  // SOLUTION 4.8: list.map with a capture of a helper function
  list.map(prices, with_tax(_, percent))
  // END
}

/// Adds `percent` percent to `price`, rounding down. (Given; no need to edit.)
pub fn with_tax(price: Int, percent: Int) -> Int {
  price + price * percent / 100
}
