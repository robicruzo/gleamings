// ANCHOR: imports
import gleam/io
import toolkit/combine.{type Combiner, Combiner}
import toolkit/email
import toolkit/queue.{type Queue} as q

// ANCHOR_END: imports

// ANCHOR: alias
pub type Inbox =
  Queue(String)

// ANCHOR_END: alias

pub fn unread_count(inbox: Inbox) -> Int {
  q.size(inbox)
}

pub fn longest_word(words: List(String)) -> String {
  let combiner: Combiner(String) = combine.longest()
  combine.combine_all(words, using: combiner)
}

pub fn max_combiner() -> Combiner(Int) {
  Combiner(empty: 0, merge: fn(a, b) {
    case a > b {
      True -> a
      False -> b
    }
  })
}

pub fn main() -> Nil {
  let assert Ok(address) = email.parse("Ada@Example.com")
  io.println(email.to_string(address))
  io.println(email.domain(address))
}
