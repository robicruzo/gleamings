import ch08_errors.{
  AddressNotFound, NoAddress, NoDigit, NoUppercase, TooShort, User, UserNotFound,
} as ex
import gleam/dict
import gleam/option.{None, Some}

pub fn ex01_parse_number_test() {
  assert ex.parse_number("3.5") == Ok(3.5)
  assert ex.parse_number(" 3 ") == Ok(3.0)
  assert ex.parse_number("-2") == Ok(-2.0)
  assert ex.parse_number("three") == Error(Nil)
}

pub fn ex02_average_test() {
  assert ex.average([1.0, 2.0, 6.0]) == Ok(3.0)
  assert ex.average([]) == Error("empty list")
}

pub fn ex03_parse_point_test() {
  assert ex.parse_point("3,4") == Ok(#(3, 4))
  assert ex.parse_point(" 3 , -4 ") == Ok(#(3, -4))
  assert ex.parse_point("3") == Error("expected x,y")
  assert ex.parse_point("3,four") == Error("not a number: four")
  assert ex.parse_point("x,y") == Error("not a number: x")
}

fn users() {
  dict.from_list([
    #(1, User("Ada", Some(10))),
    #(2, User("Bo", None)),
    #(3, User("Cy", Some(99))),
  ])
}

fn cities() {
  dict.from_list([#(10, "London")])
}

pub fn ex04_city_of_test() {
  assert ex.city_of(1, users(), cities()) == Ok("London")
  assert ex.city_of(2, users(), cities()) == Error(NoAddress("Bo"))
  assert ex.city_of(3, users(), cities()) == Error(AddressNotFound(99))
  assert ex.city_of(4, users(), cities()) == Error(UserNotFound(4))
}

pub fn ex05_validate_password_test() {
  assert ex.validate_password("Secret123") == Ok("Secret123")
  assert ex.validate_password("Ab1") == Error(TooShort)
  assert ex.validate_password("Abcdefgh") == Error(NoDigit)
  assert ex.validate_password("abcdefg1") == Error(NoUppercase)
}

pub fn ex06_parse_scores_test() {
  assert ex.parse_scores(["10", "20"]) == Ok([10, 20])
  assert ex.parse_scores(["10", "x", "y"]) == Error("bad score: x")
  assert ex.parse_scores([]) == Ok([])
}

pub fn ex07_sum_valid_test() {
  assert ex.sum_valid(["1", "two", "3", ""]) == 4
}

pub fn ex08_greeting_test() {
  assert ex.greeting("Robert", Some("Bob")) == "Hi, Bob!"
  assert ex.greeting("Robert", None) == "Hi, Robert!"
}

pub fn ex09_first_even_test() {
  assert ex.first_even([1, 3, 4, 6]) == Some(4)
  assert ex.first_even([1, 3]) == None
}
