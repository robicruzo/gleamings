//// Chapter 9 exercises: Generics, Modules, and Opaque Types

import gleam/int
import gleam/list

pub type Pair(a, b) {
  Pair(first: a, second: b)
}

/// Exercise 9.1
/// Swap the two halves of a pair. Note how the type changes.
///
pub fn swap(pair: Pair(a, b)) -> Pair(b, a) {
  todo as "9.1: Pair(first: pair.second, second: pair.first)"
}

/// Exercise 9.2
/// Apply `f` to both halves of a pair whose halves have the same type.
///
pub fn map_both(pair: Pair(a, a), f: fn(a) -> b) -> Pair(b, b) {
  todo as "9.2: Pair(f(pair.first), f(pair.second))"
}

/// A stack whose representation is hidden from other modules.
/// Tests can only use the functions below; they can't see `items`.
pub opaque type Stack(a) {
  Stack(items: List(a))
}

pub fn new_stack() -> Stack(a) {
  Stack([])
}

/// Exercise 9.3
/// Push an item onto the top of the stack.
///
pub fn push(stack: Stack(a), item: a) -> Stack(a) {
  todo as "9.3: Stack([item, ..stack.items])"
}

/// Exercise 9.4
/// Look at the top item without removing it.
///
pub fn peek(stack: Stack(a)) -> Result(a, Nil) {
  todo as "9.4: list.first(stack.items)"
}

/// Exercise 9.5
/// Remove the top item, returning it and the rest of the stack.
///
pub fn pop(stack: Stack(a)) -> Result(#(a, Stack(a)), Nil) {
  todo as "9.5: case stack.items { [] -> ... [top, ..rest] -> ... }"
}

/// A percentage that is guaranteed to be between 0 and 100.
pub opaque type Percent {
  Percent(value: Int)
}

/// Exercise 9.6
/// The smart constructor: only accept 0..100 inclusive.
///
///     percent(42) |> result.map(to_int) == Ok(42)
///     percent(101) == Error("101 is not between 0 and 100")
///
pub fn percent(value: Int) -> Result(Percent, String) {
  todo as "9.6: guard on the range, wrap with Percent(value) when valid"
}

/// Exercise 9.7
/// Read the number back out of a Percent.
///
pub fn to_int(percent: Percent) -> Int {
  todo as "9.7: percent.value"
}

/// Exercise 9.8
/// The element with the largest key, or Error(Nil) for an empty list.
/// When two elements tie, keep the first one.
///
///     max_by(["bb", "a", "cc"], string.length) == Ok("bb")
///
pub fn max_by(items: List(a), key: fn(a) -> Int) -> Result(a, Nil) {
  todo as "9.8: case on the list, then fold keeping the best so far"
}

pub type Combiner(a) {
  Combiner(empty: a, merge: fn(a, a) -> a)
}

/// Exercise 9.9
/// Combine a list of values using the combiner.
///
///     combine_all([1, 2, 3], Combiner(0, int.add)) == 6
///
pub fn combine_all(items: List(a), combiner: Combiner(a)) -> a {
  todo as "9.9: list.fold(items, combiner.empty, combiner.merge)"
}
