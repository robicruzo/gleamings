import gleam/int
import gleam/list
import gleam/string

// ANCHOR: labelled
pub fn transfer(
  amount amount: Int,
  from source: String,
  to destination: String,
) -> String {
  "Moving "
  <> int.to_string(amount)
  <> " from "
  <> source
  <> " to "
  <> destination
}

pub fn labelled_calls() -> List(String) {
  let source = "savings"
  [
    transfer(amount: 100, from: "checking", to: "savings"),
    transfer(to: "savings", amount: 100, from: "checking"),
    transfer(100, "checking", "savings"),
    transfer(amount: 5, from: source, to: "fun money"),
  ]
}

// ANCHOR_END: labelled

// ANCHOR: shorthand
pub fn shorthand() -> String {
  let amount = 20
  let destination = "rent"
  transfer(amount:, from: "checking", to: destination)
}

// ANCHOR_END: shorthand

// ANCHOR: anonymous
pub fn anonymous() -> List(Int) {
  let double = fn(x) { x * 2 }
  let numbers = [1, 2, 3]
  list.map(numbers, double)
}

// ANCHOR_END: anonymous

// ANCHOR: closures
pub fn closures() -> List(Int) {
  let bonus = 10
  let add_bonus = fn(score) { score + bonus }
  list.map([50, 60, 70], add_bonus)
}

// ANCHOR_END: closures

// ANCHOR: higher_order
pub fn apply_twice(f: fn(a) -> a, x: a) -> a {
  f(f(x))
}

pub fn make_multiplier(factor: Int) -> fn(Int) -> Int {
  fn(x) { x * factor }
}

pub fn higher_order() -> #(Int, String, Int) {
  let triple = make_multiplier(3)
  #(
    apply_twice(triple, 2),
    apply_twice(fn(s) { s <> "!" }, "hey"),
    apply_twice(make_multiplier(10), 1),
  )
}

// ANCHOR_END: higher_order

// ANCHOR: captures
pub fn captures() -> #(List(Int), List(String), List(Int)) {
  let add_one = int.add(_, 1)
  let exclaim = string.append(_, "!")
  let from_ten = int.subtract(10, _)
  #(
    list.map([1, 2, 3], add_one),
    list.map(["hi", "bye"], exclaim),
    list.map([1, 2, 3], from_ten),
  )
}

// ANCHOR_END: captures

// ANCHOR: pipes
pub fn pipes() -> #(String, String, Int) {
  let slug =
    "  Functional Programming Is Fun  "
    |> string.trim
    |> string.lowercase
    |> string.replace(" ", "-")

  let suffixed =
    "report"
    |> string.append(".csv")
    |> string.append("final_", _)

  let doubled_total =
    [1, 2, 3]
    |> list.map(fn(x) { x * 2 })
    |> int.sum

  #(slug, suffixed, doubled_total)
}

// ANCHOR_END: pipes

// ANCHOR: functions_as_data
pub fn clean(text: String) -> String {
  let steps = [
    string.trim,
    string.lowercase,
    string.replace(_, "colour", "color"),
    fn(s) { s <> "." },
  ]
  list.fold(steps, text, fn(acc, step) { step(acc) })
}
// ANCHOR_END: functions_as_data
