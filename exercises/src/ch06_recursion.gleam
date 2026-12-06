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
  todo as "6.1: [] -> 1, [first, ..rest] -> first * product(rest)"
}

/// Exercise 6.2
/// How many times does `item` appear in the list?
///
pub fn count(list: List(a), item: a) -> Int {
  todo as "6.2: a case with a guard, or a nested case on first == item"
}

/// Exercise 6.3
/// The last element of a list, or Error(Nil) if it is empty.
///
pub fn last(list: List(a)) -> Result(a, Nil) {
  todo as "6.3: patterns [], [x], and [_, ..rest]"
}

/// Exercise 6.4
/// Reverse a list using a helper function with an accumulator.
/// (This is how `list.reverse` works.)
///
pub fn reverse(list: List(a)) -> List(a) {
  todo as "6.4: call a helper reverse_loop(list, []) that moves each element onto the accumulator"
}

/// Exercise 6.5
/// Combine two lists element by element with `f`, stopping at the end of
/// the shorter list.
///
///     zip_with([1, 2, 3], [10, 20], int.add) == [11, 22]
///
pub fn zip_with(xs: List(a), ys: List(b), f: fn(a, b) -> c) -> List(c) {
  todo as "6.5: case xs, ys { [x, ..xs], [y, ..ys] -> ... ; _, _ -> [] }"
}

/// Exercise 6.6
/// Remove consecutive duplicates.
///
///     compress([1, 1, 2, 3, 3, 3, 1]) == [1, 2, 3, 1]
///
/// Hint: the pattern `[a, b, ..rest]` looks at two elements at once.
///
pub fn compress(list: List(a)) -> List(a) {
  todo as "6.6: if a == b, drop a and recurse on [b, ..rest]"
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
  todo as "6.7: a helper digits_loop(n, acc) that stops when n < 10"
}

/// Exercise 6.8
/// The Collatz sequence: if n is even, halve it; if odd, take 3n + 1.
/// How many steps does it take to reach 1?
///
///     collatz_steps(1) == 0
///     collatz_steps(6) == 8     // 6 3 10 5 16 8 4 2 1
///
pub fn collatz_steps(n: Int) -> Int {
  todo as "6.8: recursion on numbers; carry the step count in a helper or add 1 each time"
}

pub type Tree {
  Leaf
  Node(left: Tree, value: Int, right: Tree)
}

/// Exercise 6.9
/// The sum of every value in a tree.
///
pub fn tree_sum(tree: Tree) -> Int {
  todo as "6.9: Leaf -> 0, Node(left:, value:, right:) -> recurse both sides"
}

/// Exercise 6.10
/// The depth of a tree: a Leaf has depth 0, a Node is one deeper than its
/// deepest child.
///
pub fn tree_depth(tree: Tree) -> Int {
  todo as "6.10: 1 + int.max(depth of left, depth of right)"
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
  todo as "6.11: string.to_graphemes, then a recursive helper with (current, count) state"
}
