import crash
import gleam/float
import gleam/option.{None, Some}
import gleeunit
import results.{InvalidAge, NameMissing, Profile, TooYoung}
import signup.{User}
import use_demo

pub fn main() -> Nil {
  gleeunit.main()
}

pub fn basic_test() {
  assert results.safe_divide(10, 2) == Ok(5)
  assert results.safe_divide(1, 0) == Error("division by zero")
  assert results.describe_division(10, 0) == "Couldn't divide: division by zero"
}

pub fn explain_test() {
  assert results.explain(InvalidAge("ten")) == "\"ten\" is not an age"
  assert results.explain(TooYoung(9)) == "You must be 13 or older (you said 9)"
  assert results.explain(NameMissing) == "Please tell us your name"
}

pub fn helpers_test() {
  assert results.helpers()
    == ["Ok(40)", "Error(\"nope\")", "Error(\"NOPE\")", "0", "True"]
}

pub fn parse_age_test() {
  assert results.parse_age_nested("30") == Ok(30)
  assert results.parse_age_nested("x") == Error(InvalidAge("x"))
  assert results.parse_age_nested("9") == Error(TooYoung(9))
  assert results.parse_age_chained("30") == Ok(30)
  assert results.parse_age_chained("x") == Error(InvalidAge("x"))
  assert results.parse_age_chained(" 9 ") == Error(TooYoung(9))
}

pub fn lists_test() {
  assert results.parse_all(["1", "2"]) == Ok([1, 2])
  assert results.parse_all(["1", "x", "2"]) == Error(Nil)
  assert results.parse_what_you_can(["1", "x", "2"]) == [1, 2]
  assert results.parse_and_report(["1", "x", "2"]) == #([2, 1], [Nil])
}

pub fn option_test() {
  assert results.display_name(Profile("Robert", Some("Bob"))) == "Bob"
  assert results.display_name(Profile("Robert", None)) == "Robert"
  assert results.display_name_short(Profile("Robert", None)) == "Robert"
}

pub fn signup_test() {
  let ada = User("Ada", 36, "ada@example.com")
  assert signup.signup("Ada", "36", "ada@example.com") == Ok(ada)
  assert signup.signup_pyramid("Ada", "36", "ada@example.com") == Ok(ada)
  assert signup.signup("", "36", "ada@example.com") == Error(signup.NameMissing)
  assert signup.signup("Ada", "12", "nope") == Error(signup.TooYoung(12))
  assert signup.signup_pyramid("Ada", "36", "nope")
    == Error(signup.InvalidEmail("nope"))
  assert signup.signup_all_errors("", "12", "nope")
    == Error([
      signup.NameMissing,
      signup.TooYoung(12),
      signup.InvalidEmail("nope"),
    ])
  assert signup.signup_all_errors("Ada", "36", "a@b")
    == Ok(User("Ada", 36, "a@b"))
}

pub fn use_test() {
  assert use_demo.callback_style() == 3
  assert use_demo.use_style() == 3
  assert use_demo.pairs() == [#(1, "a"), #(1, "b"), #(2, "a"), #(2, "b")]
  assert use_demo.withdraw(100, 30) == Ok(70)
  assert use_demo.withdraw(100, 300) == Error("insufficient funds")
  assert use_demo.withdraw(100, -1) == Error("amount must be positive")
}

pub fn crash_test() {
  assert crash.port() == 8080
}

pub fn float_parse_needs_a_dot_test() {
  assert float.parse("3") == Error(Nil)
  assert float.parse("3.0") == Ok(3.0)
}
