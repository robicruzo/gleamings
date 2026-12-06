// ANCHOR: tree
pub type Tree {
  Leaf
  Node(left: Tree, value: Int, right: Tree)
}

pub fn insert(tree: Tree, value: Int) -> Tree {
  case tree {
    Leaf -> Node(Leaf, value, Leaf)
    Node(left:, value: v, ..) if value < v ->
      Node(..tree, left: insert(left, value))
    Node(right:, value: v, ..) if value > v ->
      Node(..tree, right: insert(right, value))
    Node(..) -> tree
  }
}

pub fn contains(tree: Tree, value: Int) -> Bool {
  case tree {
    Leaf -> False
    Node(left:, value: v, ..) if value < v -> contains(left, value)
    Node(right:, value: v, ..) if value > v -> contains(right, value)
    Node(..) -> True
  }
}

pub fn to_list(tree: Tree) -> List(Int) {
  case tree {
    Leaf -> []
    Node(left:, value:, right:) -> {
      let smaller = to_list(left)
      let bigger = to_list(right)
      append(smaller, [value, ..bigger])
    }
  }
}

fn append(first: List(a), second: List(a)) -> List(a) {
  case first {
    [] -> second
    [x, ..rest] -> [x, ..append(rest, second)]
  }
}

// ANCHOR_END: tree

// ANCHOR: from_list
pub fn from_list(values: List(Int)) -> Tree {
  from_list_loop(values, Leaf)
}

fn from_list_loop(values: List(Int), tree: Tree) -> Tree {
  case values {
    [] -> tree
    [first, ..rest] -> from_list_loop(rest, insert(tree, first))
  }
}
// ANCHOR_END: from_list
