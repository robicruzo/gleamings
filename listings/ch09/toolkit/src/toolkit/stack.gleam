//// A last-in, first-out stack.

// ANCHOR: stack
/// A stack of items of any type.
pub type Stack(a) {
  Stack(items: List(a))
}

pub fn new() -> Stack(a) {
  Stack([])
}

pub fn push(stack: Stack(a), item: a) -> Stack(a) {
  Stack([item, ..stack.items])
}

pub fn pop(stack: Stack(a)) -> Result(#(a, Stack(a)), Nil) {
  case stack.items {
    [] -> Error(Nil)
    [top, ..rest] -> Ok(#(top, Stack(rest)))
  }
}
// ANCHOR_END: stack
