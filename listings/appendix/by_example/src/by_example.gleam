//// Appendix A: Gleam by Example. Every snippet in the appendix is a
//// function in this file, and test/by_example_test.gleam checks them all.

import gleam/dict
import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/result
import gleam/string

// ANCHOR: values
pub fn values() -> #(Int, Float, String, Bool, Nil) {
  let count = 42
  let ratio = 0.75
  let name = "Lucy"
  let ready = True
  #(count, ratio, name, ready, Nil)
}

// ANCHOR_END: values

// ANCHOR: arithmetic
pub fn arithmetic() -> List(String) {
  [
    int.to_string(7 + 3 * 2),
    int.to_string(7 / 2),
    int.to_string(7 % 2),
    float_to_string(7.0 /. 2.0),
    float_to_string(int.to_float(7) *. 1.5),
  ]
}

fn float_to_string(x: Float) -> String {
  string.inspect(x)
}

// ANCHOR_END: arithmetic

// ANCHOR: strings
pub fn strings() -> List(String) {
  let name = "gleam"
  [
    "Hello, " <> name <> "!",
    string.uppercase(name),
    string.replace("a-b-c", "-", "+"),
    string.join(["a", "b", "c"], ", "),
    string.inspect(string.split("a,b", ",")),
  ]
}

// ANCHOR_END: strings

// ANCHOR: functions
pub fn add(a: Int, b: Int) -> Int {
  a + b
}

pub fn functions() -> List(Int) {
  let double = fn(x) { x * 2 }
  let add_ten = add(10, _)
  [double(4), add_ten(5), add(1, 2) |> double]
}

// ANCHOR_END: functions

// ANCHOR: labels
pub fn greet(greeting greeting: String, name name: String) -> String {
  greeting <> ", " <> name
}

pub fn labels() -> List(String) {
  let name = "Ada"
  [greet(greeting: "Hi", name: "Bo"), greet(name:, greeting: "Hello")]
}

// ANCHOR_END: labels

// ANCHOR: case
pub fn describe(n: Int) -> String {
  case n {
    0 -> "zero"
    1 | 2 | 3 -> "small"
    n if n < 0 -> "negative"
    _ -> "big"
  }
}

// ANCHOR_END: case

// ANCHOR: custom_types
pub type Shape {
  Circle(radius: Float)
  Square(side: Float)
}

pub fn area(shape: Shape) -> Float {
  case shape {
    Circle(radius:) -> 3.14 *. radius *. radius
    Square(side:) -> side *. side
  }
}

// ANCHOR_END: custom_types

// ANCHOR: records
pub type User {
  User(name: String, age: Int)
}

pub fn records() -> #(String, User) {
  let ada = User(name: "Ada", age: 36)
  let older = User(..ada, age: ada.age + 1)
  #(ada.name, older)
}

// ANCHOR_END: records

// ANCHOR: lists
pub fn lists() -> List(Int) {
  [1, 2, 3, 4, 5, 6]
  |> list.filter(int.is_even)
  |> list.map(fn(x) { x * 10 })
}

pub fn sum(numbers: List(Int)) -> Int {
  case numbers {
    [] -> 0
    [first, ..rest] -> first + sum(rest)
  }
}

// ANCHOR_END: lists

// ANCHOR: tuples
pub fn tuples() -> Int {
  let pair = #("width", 3)
  let #(_label, value) = pair
  value + pair.1
}

// ANCHOR_END: tuples

// ANCHOR: dicts
pub fn dicts() -> Result(Int, Nil) {
  dict.new()
  |> dict.insert("apples", 3)
  |> dict.insert("pears", 5)
  |> dict.get("pears")
}

// ANCHOR_END: dicts

// ANCHOR: results
pub fn parse_positive(text: String) -> Result(Int, String) {
  use n <- result.try(int.parse(text) |> result.replace_error("not a number"))
  case n > 0 {
    True -> Ok(n)
    False -> Error("not positive")
  }
}

// ANCHOR_END: results

// ANCHOR: options
pub fn options(nickname: Option(String)) -> String {
  case nickname {
    Some(nick) -> "Hi, " <> nick
    None -> "Hi there"
  }
}

// ANCHOR_END: options

// ANCHOR: fold
pub fn fold() -> #(Int, String) {
  let total = list.fold([1, 2, 3], 0, fn(acc, x) { acc + x })
  let initials =
    list.fold(["ada", "bo"], "", fn(acc, name) {
      acc <> string.uppercase(string.slice(name, 0, 1))
    })
  #(total, initials)
}

// ANCHOR_END: fold

// ANCHOR: constants
pub const max_retries = 3

pub type Config {
  Config(retries: Int, verbose: Bool)
}

pub const default_config = Config(retries: max_retries, verbose: False)
// ANCHOR_END: constants
