//// Chapter 6 exercises: Lists and Recursion
////
//// Write these with pattern matching and recursion. Don't use `gleam/list`
//// (except where a hint says so): the point is to practise the technique
//// that `gleam/list` is built from.

import gleam/int
import gleam/string

/// Exercise 6.1
/// Multiply all the numbers together. The product of an empty list is 1.
///
pub fn product(numbers: List(Int)) -> Int {
  // SOLUTION 6.1: [] -> 1, [first, ..rest] -> first * product(rest)
  case numbers {
    [] -> 1
    [first, ..rest] -> first * product(rest)
  }
  // END
}

/// Exercise 6.2
/// How many times does `item` appear in the list?
///
pub fn count(list: List(a), item: a) -> Int {
  // SOLUTION 6.2: a case with a guard, or a nested case on first == item
  case list {
    [] -> 0
    [first, ..rest] if first == item -> 1 + count(rest, item)
    [_, ..rest] -> count(rest, item)
  }
  // END
}

/// Exercise 6.3
/// The last element of a list, or Error(Nil) if it is empty.
///
pub fn last(list: List(a)) -> Result(a, Nil) {
  // SOLUTION 6.3: patterns [], [x], and [_, ..rest]
  case list {
    [] -> Error(Nil)
    [x] -> Ok(x)
    [_, ..rest] -> last(rest)
  }
  // END
}

/// Exercise 6.4
/// Reverse a list using a helper function with an accumulator.
/// (This is how `list.reverse` works.)
///
pub fn reverse(list: List(a)) -> List(a) {
  // SOLUTION 6.4: call a helper reverse_loop(list, []) that moves each element onto the accumulator
  reverse_loop(list, [])
  // END
}

// SOLUTION 6.4: (the helper)
fn reverse_loop(list: List(a), acc: List(a)) -> List(a) {
  case list {
    [] -> acc
    [first, ..rest] -> reverse_loop(rest, [first, ..acc])
  }
}

// END

/// Exercise 6.5
/// Combine two lists element by element with `f`, stopping at the end of
/// the shorter list.
///
///     zip_with([1, 2, 3], [10, 20], int.add) == [11, 22]
///
pub fn zip_with(xs: List(a), ys: List(b), f: fn(a, b) -> c) -> List(c) {
  // SOLUTION 6.5: case xs, ys { [x, ..xs], [y, ..ys] -> ... ; _, _ -> [] }
  case xs, ys {
    [x, ..xs], [y, ..ys] -> [f(x, y), ..zip_with(xs, ys, f)]
    _, _ -> []
  }
  // END
}

/// Exercise 6.6
/// Remove consecutive duplicates.
///
///     compress([1, 1, 2, 3, 3, 3, 1]) == [1, 2, 3, 1]
///
/// Hint: the pattern `[a, b, ..rest]` looks at two elements at once.
///
pub fn compress(list: List(a)) -> List(a) {
  // SOLUTION 6.6: if a == b, drop a and recurse on [b, ..rest]
  case list {
    [a, b, ..rest] if a == b -> compress([b, ..rest])
    [a, ..rest] -> [a, ..compress(rest)]
    [] -> []
  }
  // END
}

/// Exercise 6.7
/// The decimal digits of a non-negative number, most significant first.
///
///     digits(1234) == [1, 2, 3, 4]
///     digits(0) == [0]
///
/// Hint: `n % 10` is the last digit and `n / 10` drops it. An accumulator
/// gives you the right order for free.
///
pub fn digits(n: Int) -> List(Int) {
  // SOLUTION 6.7: a helper digits_loop(n, acc) that stops when n < 10
  digits_loop(n, [])
  // END
}

// SOLUTION 6.7: (the helper)
fn digits_loop(n: Int, acc: List(Int)) -> List(Int) {
  case n < 10 {
    True -> [n, ..acc]
    False -> digits_loop(n / 10, [n % 10, ..acc])
  }
}

// END

/// Exercise 6.8
/// The Collatz sequence: if n is even, halve it; if odd, take 3n + 1.
/// How many steps does it take to reach 1?
///
///     collatz_steps(1) == 0
///     collatz_steps(6) == 8     // 6 3 10 5 16 8 4 2 1
///
pub fn collatz_steps(n: Int) -> Int {
  // SOLUTION 6.8: recursion on numbers; carry the step count in a helper or add 1 each time
  case n {
    1 -> 0
    _ ->
      case n % 2 {
        0 -> 1 + collatz_steps(n / 2)
        _ -> 1 + collatz_steps(3 * n + 1)
      }
  }
  // END
}

pub type Tree {
  Leaf
  Node(left: Tree, value: Int, right: Tree)
}

/// Exercise 6.9
/// The sum of every value in a tree.
///
pub fn tree_sum(tree: Tree) -> Int {
  // SOLUTION 6.9: Leaf -> 0, Node(left:, value:, right:) -> recurse both sides
  case tree {
    Leaf -> 0
    Node(left:, value:, right:) -> tree_sum(left) + value + tree_sum(right)
  }
  // END
}

/// Exercise 6.10
/// The depth of a tree: a Leaf has depth 0, a Node is one deeper than its
/// deepest child.
///
pub fn tree_depth(tree: Tree) -> Int {
  // SOLUTION 6.10: 1 + int.max(depth of left, depth of right)
  case tree {
    Leaf -> 0
    Node(left:, right:, ..) -> 1 + int.max(tree_depth(left), tree_depth(right))
  }
  // END
}

/// Exercise 6.11
/// Run-length encode a string.
///
///     encode("aaabccdddd") == "3a1b2c4d"
///     encode("") == ""
///
/// Hint: `string.to_graphemes` gives you a List(String). Write a helper that
/// walks the list carrying the current character and how many you've seen.
///
pub fn encode(text: String) -> String {
  // SOLUTION 6.11: string.to_graphemes, then a recursive helper with (current, count) state
  case string.to_graphemes(text) {
    [] -> ""
    [first, ..rest] -> encode_loop(rest, first, 1, "")
  }
  // END
}

// SOLUTION 6.11: (the helper)
fn encode_loop(
  chars: List(String),
  current: String,
  count: Int,
  acc: String,
) -> String {
  let flushed = acc <> int.to_string(count) <> current
  case chars {
    [] -> flushed
    [next, ..rest] if next == current ->
      encode_loop(rest, current, count + 1, acc)
    [next, ..rest] -> encode_loop(rest, next, 1, flushed)
  }
}
// END
