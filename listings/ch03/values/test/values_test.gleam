import gleeunit
import values

pub fn main() -> Nil {
  gleeunit.main()
}

pub fn shadowing_test() {
  assert values.shadowing() == "Hello, world"
}

pub fn closure_test() {
  assert values.shadowing_is_not_mutation() == #(1, 2)
}

pub fn cart_test() {
  assert values.cart_demo() == #(["milk"], ["eggs", "milk"])
}

pub fn expressions_test() {
  assert values.describe_order(3, 20) == "3 items, total 60"
  assert values.describe_order(1, 20) == "1 item, total 25"
}

pub fn constants_test() {
  assert values.shipping_cost(50) == 0
  assert values.shipping_cost(49) == 5
  assert values.supported_currencies == ["EUR", "GBP", "USD"]
}

pub fn destructuring_test() {
  assert values.destructuring() == "Ada is at 3,4"
}

pub fn annotations_test() {
  assert values.annotations() == [3, 1, 2, 3]
}
