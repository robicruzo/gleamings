pub fn describe(answer: Result(Int, Nil)) -> String {
  case answer {
    Ok(0) -> "zero"
    Ok(_) -> "some number"
  }
}

pub fn main() -> Nil {
  Nil
}
