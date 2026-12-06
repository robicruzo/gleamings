import functions
import gleeunit

pub fn main() -> Nil {
  gleeunit.main()
}

pub fn labelled_test() {
  assert functions.labelled_calls()
    == [
      "Moving 100 from checking to savings",
      "Moving 100 from checking to savings",
      "Moving 100 from checking to savings",
      "Moving 5 from savings to fun money",
    ]
  assert functions.shorthand() == "Moving 20 from checking to rent"
}

pub fn anonymous_test() {
  assert functions.anonymous() == [2, 4, 6]
  assert functions.closures() == [60, 70, 80]
}

pub fn higher_order_test() {
  assert functions.higher_order() == #(18, "hey!!", 100)
}

pub fn captures_test() {
  assert functions.captures() == #([2, 3, 4], ["hi!", "bye!"], [9, 8, 7])
}

pub fn pipes_test() {
  assert functions.pipes()
    == #("functional-programming-is-fun", "final_report.csv", 12)
}

pub fn functions_as_data_test() {
  assert functions.clean("  My Favourite COLOUR is Pink ")
    == "my favourite color is pink."
}
