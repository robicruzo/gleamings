//// Chapter 8 exercises: Errors Are Values

import gleam/bool
import gleam/dict.{type Dict}
import gleam/float
import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/result
import gleam/string

/// Exercise 8.1
/// Parse a number that may or may not have a decimal point.
/// Careful: `float.parse("3")` is an Error in Gleam! Try a float first,
/// and fall back to parsing an int and converting it.
///
///     parse_number("3.5") == Ok(3.5)
///     parse_number(" 3 ") == Ok(3.0)
///     parse_number("three") == Error(Nil)
///
pub fn parse_number(text: String) -> Result(Float, Nil) {
  // SOLUTION 8.1: result.lazy_or(float.parse(t), fn() { int.parse(t) |> result.map(int.to_float) })
  let text = string.trim(text)
  float.parse(text)
  |> result.lazy_or(fn() { int.parse(text) |> result.map(int.to_float) })
  // END
}

/// Exercise 8.2
/// The average of a list of floats, or Error("empty list") for an empty list.
///
pub fn average(numbers: List(Float)) -> Result(Float, String) {
  // SOLUTION 8.2: case on the list; float.sum / int.to_float(list.length)
  case numbers {
    [] -> Error("empty list")
    _ -> Ok(float.sum(numbers) /. int.to_float(list.length(numbers)))
  }
  // END
}

/// Exercise 8.3
/// Parse a point written as "x,y".
///
///     parse_point("3,4") == Ok(#(3, 4))
///     parse_point("3") == Error("expected x,y")
///     parse_point("3,four") == Error("not a number: four")
///
/// Use `string.split_once` and `use ... <- result.try(...)`.
///
pub fn parse_point(text: String) -> Result(#(Int, Int), String) {
  // SOLUTION 8.3: use #(x, y) <- result.try(split_once ... |> result.replace_error("expected x,y"))
  use #(x, y) <- result.try(
    string.split_once(text, ",") |> result.replace_error("expected x,y"),
  )
  use x <- result.try(parse_int(x))
  use y <- result.try(parse_int(y))
  Ok(#(x, y))
  // END
}

// SOLUTION 8.3: (helper)
fn parse_int(text: String) -> Result(Int, String) {
  let text = string.trim(text)
  int.parse(text) |> result.replace_error("not a number: " <> text)
}

// END

pub type User {
  User(name: String, address_id: Option(Int))
}

pub type LookupError {
  UserNotFound(id: Int)
  NoAddress(name: String)
  AddressNotFound(id: Int)
}

/// Exercise 8.4
/// Find the city a user lives in.
///   - if the user id isn't in `users`: Error(UserNotFound(id))
///   - if the user's address_id is None: Error(NoAddress(name))
///   - if the address id isn't in `cities`: Error(AddressNotFound(id))
///
/// `dict.get` returns Result(value, Nil): use `result.replace_error` to turn
/// Nil into a LookupError, then chain the steps with `use`.
///
pub fn city_of(
  user_id: Int,
  users: Dict(Int, User),
  cities: Dict(Int, String),
) -> Result(String, LookupError) {
  // SOLUTION 8.4: three steps chained with use <- result.try(...)
  use user <- result.try(
    dict.get(users, user_id) |> result.replace_error(UserNotFound(user_id)),
  )
  use address_id <- result.try(option.to_result(
    user.address_id,
    NoAddress(user.name),
  ))
  dict.get(cities, address_id)
  |> result.replace_error(AddressNotFound(address_id))
  // END
}

pub type PasswordError {
  TooShort
  NoDigit
  NoUppercase
}

/// Exercise 8.5
/// Validate a password. Check, in this order:
///   at least 8 characters, else TooShort;
///   contains a digit, else NoDigit;
///   contains an uppercase letter, else NoUppercase.
/// Return the password itself if it is valid.
///
/// Hint: `use <- bool.guard(when: ..., return: Error(...))`. For the checks,
/// look at each grapheme: a character is uppercase if it differs from its
/// lowercase version.
///
pub fn validate_password(password: String) -> Result(String, PasswordError) {
  // SOLUTION 8.5: three bool.guard lines, then Ok(password)
  let chars = string.to_graphemes(password)
  let has_digit = list.any(chars, fn(c) { result.is_ok(int.parse(c)) })
  let has_upper = list.any(chars, fn(c) { string.lowercase(c) != c })
  use <- bool.guard(when: string.length(password) < 8, return: Error(TooShort))
  use <- bool.guard(when: !has_digit, return: Error(NoDigit))
  use <- bool.guard(when: !has_upper, return: Error(NoUppercase))
  Ok(password)
  // END
}

/// Exercise 8.6
/// Parse every score. If any is invalid, fail with a message naming the
/// first bad one.
///
///     parse_scores(["10", "20"]) == Ok([10, 20])
///     parse_scores(["10", "x", "y"]) == Error("bad score: x")
///
pub fn parse_scores(inputs: List(String)) -> Result(List(Int), String) {
  // SOLUTION 8.6: list.try_map with a function that replaces the error
  list.try_map(inputs, fn(input) {
    int.parse(input) |> result.replace_error("bad score: " <> input)
  })
  // END
}

/// Exercise 8.7
/// Add up the inputs that are valid integers and ignore the rest.
///
pub fn sum_valid(inputs: List(String)) -> Int {
  // SOLUTION 8.7: list.filter_map(inputs, int.parse) |> int.sum
  inputs
  |> list.filter_map(int.parse)
  |> int.sum
  // END
}

/// Exercise 8.8
/// Greet someone by nickname if they have one.
///
///     greeting("Robert", Some("Bob")) == "Hi, Bob!"
///     greeting("Robert", None) == "Hi, Robert!"
///
pub fn greeting(name: String, nickname: Option(String)) -> String {
  // SOLUTION 8.8: case nickname { Some(n) -> ... None -> ... } or option.unwrap
  "Hi, " <> option.unwrap(nickname, name) <> "!"
  // END
}

/// Exercise 8.9
/// The first even number in a list, as an Option.
///
/// Hint: `list.find` returns a Result; `option.from_result` converts it.
///
pub fn first_even(numbers: List(Int)) -> Option(Int) {
  // SOLUTION 8.9: list.find(numbers, int.is_even) |> option.from_result
  case list.find(numbers, int.is_even) {
    Ok(n) -> Some(n)
    Error(Nil) -> None
  }
  // END
}
