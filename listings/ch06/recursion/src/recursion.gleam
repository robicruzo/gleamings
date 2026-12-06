import gleam/io
import gleam/string

// ANCHOR: length
pub fn length(list: List(a)) -> Int {
  case list {
    [] -> 0
    [_, ..rest] -> 1 + length(rest)
  }
}

// ANCHOR_END: length

// ANCHOR: sum
pub fn sum(numbers: List(Int)) -> Int {
  case numbers {
    [] -> 0
    [first, ..rest] -> first + sum(rest)
  }
}

// ANCHOR_END: sum

// ANCHOR: sum_tail
pub fn sum_tail(numbers: List(Int)) -> Int {
  sum_loop(numbers, 0)
}

fn sum_loop(numbers: List(Int), total: Int) -> Int {
  case numbers {
    [] -> total
    [first, ..rest] -> sum_loop(rest, total + first)
  }
}

// ANCHOR_END: sum_tail

// ANCHOR: map
pub fn map(list: List(a), f: fn(a) -> b) -> List(b) {
  map_loop(list, f, [])
}

fn map_loop(list: List(a), f: fn(a) -> b, acc: List(b)) -> List(b) {
  case list {
    [] -> reverse(acc)
    [first, ..rest] -> map_loop(rest, f, [f(first), ..acc])
  }
}

pub fn reverse(list: List(a)) -> List(a) {
  reverse_loop(list, [])
}

fn reverse_loop(list: List(a), acc: List(a)) -> List(a) {
  case list {
    [] -> acc
    [first, ..rest] -> reverse_loop(rest, [first, ..acc])
  }
}

// ANCHOR_END: map

// ANCHOR: filter
pub fn filter(list: List(a), keep: fn(a) -> Bool) -> List(a) {
  filter_loop(list, keep, [])
}

fn filter_loop(list: List(a), keep: fn(a) -> Bool, acc: List(a)) -> List(a) {
  case list {
    [] -> reverse(acc)
    [first, ..rest] ->
      case keep(first) {
        True -> filter_loop(rest, keep, [first, ..acc])
        False -> filter_loop(rest, keep, acc)
      }
  }
}

// ANCHOR_END: filter

// ANCHOR: fold
pub fn fold(over list: List(a), from initial: b, with f: fn(b, a) -> b) -> b {
  case list {
    [] -> initial
    [first, ..rest] -> fold(rest, f(initial, first), f)
  }
}

pub fn fold_examples() -> #(Int, Int, List(Int), String) {
  let numbers = [3, 1, 4, 1, 5]
  #(
    fold(numbers, 0, fn(total, n) { total + n }),
    fold(numbers, 0, fn(biggest, n) {
      case n > biggest {
        True -> n
        False -> biggest
      }
    }),
    fold(numbers, [], fn(acc, n) { [n, ..acc] }),
    fold(numbers, "", fn(acc, n) { acc <> string.inspect(n) }),
  )
}

// ANCHOR_END: fold

// ANCHOR: patterns
pub fn describe(list: List(Int)) -> String {
  case list {
    [] -> "empty"
    [x] -> "just " <> string.inspect(x)
    [x, y] -> "a pair: " <> string.inspect(x) <> " and " <> string.inspect(y)
    [0, ..] -> "starts with zero"
    [first, second, ..rest] ->
      string.inspect(first)
      <> ", "
      <> string.inspect(second)
      <> ", and "
      <> string.inspect(length(rest))
      <> " more"
  }
}

// ANCHOR_END: patterns

// ANCHOR: pairs
pub fn pairwise_differences(numbers: List(Int)) -> List(Int) {
  case numbers {
    [a, b, ..rest] -> [b - a, ..pairwise_differences([b, ..rest])]
    _ -> []
  }
}

// ANCHOR_END: pairs

// ANCHOR: numbers
pub fn countdown(n: Int) -> List(Int) {
  case n {
    0 -> [0]
    _ -> [n, ..countdown(n - 1)]
  }
}

pub fn gcd(a: Int, b: Int) -> Int {
  case b {
    0 -> a
    _ -> gcd(b, a % b)
  }
}

// ANCHOR_END: numbers

pub fn main() -> Nil {
  io.println(describe([1, 2, 3, 4, 5]))
}
