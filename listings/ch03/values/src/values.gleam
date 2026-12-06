import gleam/int
import gleam/io
import gleam/string

// ANCHOR: shadowing
pub fn shadowing() -> String {
  let message = "  hello, world  "
  let message = string.trim(message)
  let message = string.capitalise(message)
  message
}

// ANCHOR_END: shadowing

// ANCHOR: closure
pub fn shadowing_is_not_mutation() -> #(Int, Int) {
  let x = 1
  let get_x = fn() { x }
  let x = 2
  #(get_x(), x)
}

// ANCHOR_END: closure

// ANCHOR: cart
pub fn add_item(cart: List(String), item: String) -> List(String) {
  [item, ..cart]
}

pub fn cart_demo() -> #(List(String), List(String)) {
  let my_cart = ["milk"]
  let your_cart = add_item(my_cart, "eggs")
  #(my_cart, your_cart)
}

// ANCHOR_END: cart

// ANCHOR: expressions
pub fn describe_order(items: Int, unit_price: Int) -> String {
  let total = items * unit_price

  let shipping = case total >= 50 {
    True -> 0
    False -> 5
  }

  let summary = {
    let item_word = case items {
      1 -> "item"
      _ -> "items"
    }
    int.to_string(items) <> " " <> item_word
  }

  summary <> ", total " <> int.to_string(total + shipping)
}

// ANCHOR_END: expressions

// ANCHOR: constants
const free_shipping_threshold = 50

pub const supported_currencies = ["EUR", "GBP", "USD"]

pub fn shipping_cost(total: Int) -> Int {
  case total >= free_shipping_threshold {
    True -> 0
    False -> 5
  }
}

// ANCHOR_END: constants

// ANCHOR: destructuring
pub fn destructuring() -> String {
  let point = #(3, 4)
  let #(x, y) = point

  let #(name, _age) = #("Ada", 36)

  name <> " is at " <> int.to_string(x) <> "," <> int.to_string(y)
}

// ANCHOR_END: destructuring

// ANCHOR: annotations
pub fn annotations() -> List(Int) {
  let count: Int = 3
  let names: List(String) = []
  let anything_goes: List(_) = [1, 2, 3]
  let _ = names
  [count, ..anything_goes]
}

// ANCHOR_END: annotations

pub fn main() -> Nil {
  io.println(shadowing())
  io.println(describe_order(3, 20))
  io.println(destructuring())
}
