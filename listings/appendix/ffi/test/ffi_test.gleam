import ffi
import gleeunit

pub fn main() -> Nil {
  gleeunit.main()
}

pub fn existing_test() {
  assert ffi.seq(1, 4) == [1, 2, 3, 4]
  assert ffi.pi() >. 3.14
  assert ffi.pi() <. 3.15
}

pub fn own_test() {
  let assert Ok(_) = ffi.get_env("PATH")
  assert ffi.get_env("GLEAMINGS_SURELY_NOT_SET") == Error(Nil)
  assert ffi.uptime() >= 0
}

pub fn custom_type_test() {
  assert ffi.describe(ffi.Celsius(21.5)) == "21.5°C"
  assert ffi.describe(ffi.Fahrenheit(70.0)) == "70.0°F"
}
