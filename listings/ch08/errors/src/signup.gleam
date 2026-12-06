import gleam/int
import gleam/list
import gleam/result
import gleam/string

pub type SignupError {
  InvalidAge(input: String)
  TooYoung(age: Int)
  NameMissing
  InvalidEmail(input: String)
}

pub type User {
  User(name: String, age: Int, email: String)
}

fn parse_name(text: String) -> Result(String, SignupError) {
  case string.trim(text) {
    "" -> Error(NameMissing)
    name -> Ok(name)
  }
}

fn parse_age(text: String) -> Result(Int, SignupError) {
  use age <- result.try(
    int.parse(string.trim(text)) |> result.replace_error(InvalidAge(text)),
  )
  case age < 13 {
    True -> Error(TooYoung(age))
    False -> Ok(age)
  }
}

fn parse_email(text: String) -> Result(String, SignupError) {
  let email = string.trim(text)
  case string.split(email, "@") {
    [local, domain] if local != "" && domain != "" -> Ok(email)
    _ -> Error(InvalidEmail(text))
  }
}

// ANCHOR: pyramid
pub fn signup_pyramid(
  name: String,
  age: String,
  email: String,
) -> Result(User, SignupError) {
  result.try(parse_name(name), fn(name) {
    result.try(parse_age(age), fn(age) {
      result.try(parse_email(email), fn(email) { Ok(User(name:, age:, email:)) })
    })
  })
}

// ANCHOR_END: pyramid

// ANCHOR: use
pub fn signup(
  name: String,
  age: String,
  email: String,
) -> Result(User, SignupError) {
  use name <- result.try(parse_name(name))
  use age <- result.try(parse_age(age))
  use email <- result.try(parse_email(email))
  Ok(User(name:, age:, email:))
}

// ANCHOR_END: use

// ANCHOR: all_errors
pub fn signup_all_errors(
  name: String,
  age: String,
  email: String,
) -> Result(User, List(SignupError)) {
  let name = parse_name(name)
  let age = parse_age(age)
  let email = parse_email(email)
  case name, age, email {
    Ok(name), Ok(age), Ok(email) -> Ok(User(name:, age:, email:))
    _, _, _ ->
      [
        result.replace(name, Nil),
        result.replace(age, Nil),
        result.replace(email, Nil),
      ]
      |> list.filter_map(fn(r) {
        case r {
          Ok(Nil) -> Error(Nil)
          Error(e) -> Ok(e)
        }
      })
      |> Error
  }
}
// ANCHOR_END: all_errors
