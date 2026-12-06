import gleam/int
import gleam/list
import gleam/string

// ANCHOR: combiner
/// Everything `combine_all` needs to know about a type: a starting value,
/// and how to merge two values into one.
pub type Combiner(a) {
  Combiner(empty: a, merge: fn(a, a) -> a)
}

pub fn combine_all(items: List(a), using combiner: Combiner(a)) -> a {
  list.fold(items, combiner.empty, combiner.merge)
}

pub const sum = Combiner(empty: 0, merge: int.add)

pub const product = Combiner(empty: 1, merge: int.multiply)

pub const text = Combiner(empty: "", merge: string.append)

pub fn longest() -> Combiner(String) {
  Combiner(empty: "", merge: fn(a, b) {
    case string.length(b) > string.length(a) {
      True -> b
      False -> a
    }
  })
}
// ANCHOR_END: combiner
