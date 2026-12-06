import gleam/io
import signup

pub fn main() -> Nil {
  case signup.signup("Ada", "36", "ada@example.com") {
    Ok(user) -> io.println("Welcome, " <> user.name <> "!")
    Error(_) -> io.println("Signup failed")
  }
}
