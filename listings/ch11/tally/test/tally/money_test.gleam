import tally/money

// ANCHOR: money_tests
pub fn parse_test() {
  assert money.parse("-4.50") == Ok(-450)
  assert money.parse("3200.00") == Ok(320_000)
  assert money.parse("12.5") == Ok(1250)
  assert money.parse("-60") == Ok(-6000)
  assert money.parse(" 7 ") == Ok(700)
}

pub fn parse_rejects_nonsense_test() {
  assert money.parse("twelve") == Error(Nil)
  assert money.parse("") == Error(Nil)
  assert money.parse("1.234") == Error(Nil)
  assert money.parse("--5") == Error(Nil)
  assert money.parse("1.2.3") == Error(Nil)
  assert money.parse("-") == Error(Nil)
}

pub fn format_test() {
  assert money.format(-115_000) == "-1,150.00"
  assert money.format(5) == "0.05"
  assert money.format(123_456_789) == "1,234,567.89"
  assert money.format(0) == "0.00"
}
// ANCHOR_END: money_tests
