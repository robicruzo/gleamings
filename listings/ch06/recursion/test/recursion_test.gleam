import gleeunit
import recursion
import tree

pub fn main() -> Nil {
  gleeunit.main()
}

pub fn basics_test() {
  assert recursion.length([1, 2, 3]) == 3
  assert recursion.length([]) == 0
  assert recursion.sum([1, 2, 3, 4]) == 10
  assert recursion.sum_tail([1, 2, 3, 4]) == 10
}

pub fn big_list_test() {
  let big = recursion.countdown(1_000_000)
  assert recursion.sum_tail(big) == 500_000_500_000
  assert recursion.sum(big) == 500_000_500_000
}

pub fn higher_order_test() {
  assert recursion.map([1, 2, 3], fn(x) { x * 10 }) == [10, 20, 30]
  assert recursion.filter([1, 2, 3, 4], fn(x) { x % 2 == 0 }) == [2, 4]
  assert recursion.reverse([1, 2, 3]) == [3, 2, 1]
  assert recursion.fold_examples() == #(14, 5, [5, 1, 4, 1, 3], "31415")
}

pub fn patterns_test() {
  assert recursion.describe([]) == "empty"
  assert recursion.describe([7]) == "just 7"
  assert recursion.describe([7, 8]) == "a pair: 7 and 8"
  assert recursion.describe([0, 1, 2]) == "starts with zero"
  assert recursion.describe([1, 2, 3, 4, 5]) == "1, 2, and 3 more"
  assert recursion.pairwise_differences([1, 4, 9, 16]) == [3, 5, 7]
  assert recursion.pairwise_differences([1]) == []
}

pub fn numbers_test() {
  assert recursion.countdown(3) == [3, 2, 1, 0]
  assert recursion.gcd(48, 18) == 6
}

pub fn tree_test() {
  let t = tree.from_list([5, 3, 8, 1, 4, 5, 9])
  assert tree.to_list(t) == [1, 3, 4, 5, 8, 9]
  assert tree.contains(t, 4)
  assert !tree.contains(t, 7)
}
