import gleam/erlang/process.{type Subject}
import gleam/int
import gleam/list

// ANCHOR: stage
pub type Item(a) {
  Item(a)
  Done
}

/// Start a process that applies `f` to everything it receives and passes
/// the result on to `next`. Returns the subject to feed it with.
pub fn stage(f: fn(a) -> b, next: Subject(Item(b))) -> Subject(Item(a)) {
  let handshake = process.new_subject()
  process.spawn(fn() {
    let inbox = process.new_subject()
    process.send(handshake, inbox)
    stage_loop(inbox, f, next)
  })
  let assert Ok(inbox) = process.receive(handshake, within: 1000)
    as "a stage should start immediately"
  inbox
}

fn stage_loop(inbox: Subject(Item(a)), f: fn(a) -> b, next: Subject(Item(b))) {
  case process.receive_forever(inbox) {
    Item(value) -> {
      process.send(next, Item(f(value)))
      stage_loop(inbox, f, next)
    }
    Done -> process.send(next, Done)
  }
}

// ANCHOR_END: stage

// ANCHOR: run
pub fn run(numbers: List(Int)) -> List(String) {
  let output = process.new_subject()
  let to_text = stage(fn(n) { "#" <> int.to_string(n) }, output)
  let square = stage(fn(n) { n * n }, to_text)
  let double = stage(fn(n) { n * 2 }, square)

  feed(double, numbers)
  drain(output, [])
}

fn feed(stage: Subject(Item(a)), values: List(a)) -> Nil {
  case values {
    [] -> process.send(stage, Done)
    [first, ..rest] -> {
      process.send(stage, Item(first))
      feed(stage, rest)
    }
  }
}

fn drain(output: Subject(Item(String)), acc: List(String)) -> List(String) {
  case process.receive(output, within: 1000) {
    Ok(Item(text)) -> drain(output, [text, ..acc])
    Ok(Done) | Error(Nil) -> list.reverse(acc)
  }
}
// ANCHOR_END: run
