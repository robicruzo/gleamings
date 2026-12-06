//// A first-in, first-out queue with fast operations at both ends.

import gleam/list

// ANCHOR: queue
/// Items enter at the back and leave from the front.
///
/// Internally: `front` holds the next items to leave, in order, and `back`
/// holds the most recent arrivals, newest first. When `front` runs out we
/// reverse `back` to refill it, so each item is reversed at most once.
pub opaque type Queue(a) {
  Queue(front: List(a), back: List(a))
}

pub fn new() -> Queue(a) {
  Queue(front: [], back: [])
}

pub fn push(queue: Queue(a), item: a) -> Queue(a) {
  Queue(..queue, back: [item, ..queue.back])
}

pub fn pop(queue: Queue(a)) -> Result(#(a, Queue(a)), Nil) {
  case queue.front, queue.back {
    [], [] -> Error(Nil)
    [first, ..rest], back -> Ok(#(first, Queue(front: rest, back:)))
    [], back -> pop(Queue(front: list.reverse(back), back: []))
  }
}

pub fn size(queue: Queue(a)) -> Int {
  list.length(queue.front) + list.length(queue.back)
}

pub fn from_list(items: List(a)) -> Queue(a) {
  Queue(front: items, back: [])
}

pub fn to_list(queue: Queue(a)) -> List(a) {
  list.append(queue.front, list.reverse(queue.back))
}
// ANCHOR_END: queue
