import gleam/int
import gleam/list
import gleam/option.{type Option, None, Some}
import gleam/result
import gleam/string

// ANCHOR: basic
pub fn safe_divide(a: Int, b: Int) -> Result(Int, String) {
  case b {
    0 -> Error("division by zero")
    _ -> Ok(a / b)
  }
}

pub fn describe_division(a: Int, b: Int) -> String {
  case safe_divide(a, b) {
    Ok(answer) -> "The answer is " <> int.to_string(answer)
    Error(reason) -> "Couldn't divide: " <> reason
  }
}

// ANCHOR_END: basic

// ANCHOR: error_type
pub type SignupError {
  InvalidAge(input: String)
  TooYoung(age: Int)
  NameMissing
}

pub fn explain(error: SignupError) -> String {
  case error {
    InvalidAge(input:) -> "\"" <> input <> "\" is not an age"
    TooYoung(age:) ->
      "You must be 13 or older (you said " <> int.to_string(age) <> ")"
    NameMissing -> "Please tell us your name"
  }
}

// ANCHOR_END: error_type

// ANCHOR: helpers
pub fn helpers() -> List(String) {
  let good: Result(Int, String) = Ok(20)
  let bad: Result(Int, String) = Error("nope")
  [
    good |> result.map(fn(n) { n * 2 }) |> string.inspect,
    bad |> result.map(fn(n) { n * 2 }) |> string.inspect,
    bad |> result.map_error(string.uppercase) |> string.inspect,
    bad |> result.unwrap(0) |> string.inspect,
    good |> result.is_ok |> string.inspect,
  ]
}

// ANCHOR_END: helpers

// ANCHOR: nested
pub fn parse_age_nested(text: String) -> Result(Int, SignupError) {
  case int.parse(string.trim(text)) {
    Error(Nil) -> Error(InvalidAge(text))
    Ok(age) ->
      case age < 13 {
        True -> Error(TooYoung(age))
        False -> Ok(age)
      }
  }
}

// ANCHOR_END: nested

// ANCHOR: chained
pub fn parse_age_chained(text: String) -> Result(Int, SignupError) {
  text
  |> string.trim
  |> int.parse
  |> result.replace_error(InvalidAge(text))
  |> result.try(fn(age) {
    case age < 13 {
      True -> Error(TooYoung(age))
      False -> Ok(age)
    }
  })
}

// ANCHOR_END: chained

// ANCHOR: lists
pub fn parse_all(inputs: List(String)) -> Result(List(Int), Nil) {
  list.try_map(inputs, int.parse)
}

pub fn parse_what_you_can(inputs: List(String)) -> List(Int) {
  list.filter_map(inputs, int.parse)
}

pub fn parse_and_report(inputs: List(String)) -> #(List(Int), List(Nil)) {
  inputs
  |> list.map(int.parse)
  |> result.partition
}

// ANCHOR_END: lists

// ANCHOR: option
pub type Profile {
  Profile(name: String, nickname: Option(String))
}

pub fn display_name(profile: Profile) -> String {
  case profile.nickname {
    Some(nick) -> nick
    None -> profile.name
  }
}

pub fn display_name_short(profile: Profile) -> String {
  option.unwrap(profile.nickname, profile.name)
}
// ANCHOR_END: option
