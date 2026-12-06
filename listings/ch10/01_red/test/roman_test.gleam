import gleeunit
import roman

pub fn main() -> Nil {
  gleeunit.main()
}

pub fn one_is_i_test() {
  assert roman.to_roman(1) == "I"
}
