import tally/csv

// ANCHOR: csv_tests
pub fn simple_fields_test() {
  assert csv.parse_line("a,b,c") == Ok(["a", "b", "c"])
  assert csv.parse_line("a,,c") == Ok(["a", "", "c"])
  assert csv.parse_line("") == Ok([""])
}

pub fn quoted_fields_test() {
  assert csv.parse_line("1,\"Coffee, large\",food")
    == Ok(["1", "Coffee, large", "food"])
  assert csv.parse_line("\"say \"\"hi\"\"\",x") == Ok(["say \"hi\"", "x"])
  assert csv.parse_line("\"oops,x") == Error(csv.UnterminatedQuote)
}
// ANCHOR_END: csv_tests
