import ch06_recursion.{Leaf, Node} as ex
import gleam/int

pub fn ex01_product_test() {
  assert ex.product([2, 3, 4]) == 24
  assert ex.product([]) == 1
}

pub fn ex02_count_test() {
  assert ex.count([1, 2, 1, 3, 1], 1) == 3
  assert ex.count(["a", "b"], "z") == 0
}

pub fn ex03_last_test() {
  assert ex.last([1, 2, 3]) == Ok(3)
  assert ex.last(["only"]) == Ok("only")
  assert ex.last([]) == Error(Nil)
}

pub fn ex04_reverse_test() {
  assert ex.reverse([1, 2, 3]) == [3, 2, 1]
  assert ex.reverse([]) == []
}

pub fn ex05_zip_with_test() {
  assert ex.zip_with([1, 2, 3], [10, 20], int.add) == [11, 22]
  assert ex.zip_with(["a", "b"], [1, 2], fn(s, n) { #(s, n) })
    == [#("a", 1), #("b", 2)]
  assert ex.zip_with([], [1], int.add) == []
}

pub fn ex06_compress_test() {
  assert ex.compress([1, 1, 2, 3, 3, 3, 1]) == [1, 2, 3, 1]
  assert ex.compress(["a"]) == ["a"]
  assert ex.compress([]) == []
}

pub fn ex07_digits_test() {
  assert ex.digits(1234) == [1, 2, 3, 4]
  assert ex.digits(0) == [0]
  assert ex.digits(907) == [9, 0, 7]
}

pub fn ex08_collatz_steps_test() {
  assert ex.collatz_steps(1) == 0
  assert ex.collatz_steps(6) == 8
  assert ex.collatz_steps(27) == 111
}

pub fn ex09_tree_sum_test() {
  let tree = Node(Node(Leaf, 1, Leaf), 2, Node(Leaf, 3, Node(Leaf, 4, Leaf)))
  assert ex.tree_sum(tree) == 10
  assert ex.tree_sum(Leaf) == 0
}

pub fn ex10_tree_depth_test() {
  let tree = Node(Node(Leaf, 1, Leaf), 2, Node(Leaf, 3, Node(Leaf, 4, Leaf)))
  assert ex.tree_depth(tree) == 3
  assert ex.tree_depth(Leaf) == 0
}

pub fn ex11_encode_test() {
  assert ex.encode("aaabccdddd") == "3a1b2c4d"
  assert ex.encode("abc") == "1a1b1c"
  assert ex.encode("") == ""
}
