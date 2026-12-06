pub fn total(prices: List(Int)) -> Int {
  case prices {
    [] -> 0
    [first, ..rest] -> first + total(rest)
  }
}

pub fn main() -> Nil {
  let prices = [3, 4]
  total(prices)
}
