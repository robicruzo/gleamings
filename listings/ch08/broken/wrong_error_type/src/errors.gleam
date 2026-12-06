import gleam/int
import gleam/result

pub type SignupError {
  InvalidAge(String)
  TooYoung(Int)
}

pub fn parse_age(text: String) -> Result(Int, SignupError) {
  use age <- result.try(int.parse(text))
  case age < 13 {
    True -> Error(TooYoung(age))
    False -> Ok(age)
  }
}
