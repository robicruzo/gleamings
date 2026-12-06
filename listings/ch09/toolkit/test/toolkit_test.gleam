import gleeunit
import toolkit
import toolkit/combine
import toolkit/email
import toolkit/queue
import toolkit/stack.{Stack}

pub fn main() -> Nil {
  gleeunit.main()
}

pub fn stack_test() {
  let s = stack.new() |> stack.push(1) |> stack.push(2)
  assert s == Stack([2, 1])
  let assert Ok(#(top, rest)) = stack.pop(s)
  assert top == 2
  assert rest == Stack([1])
  assert stack.pop(stack.new()) == Error(Nil)
}

pub fn email_test() {
  let assert Ok(e) = email.parse(" Ada@Example.COM ")
  assert email.to_string(e) == "ada@example.com"
  assert email.domain(e) == "example.com"
  assert email.parse("nope") == Error(email.MissingAt)
  assert email.parse("@x.com") == Error(email.EmptyPart)
  assert email.parse("ada@") == Error(email.EmptyPart)
}

pub fn queue_test() {
  let q = queue.new() |> queue.push("a") |> queue.push("b") |> queue.push("c")
  assert queue.size(q) == 3
  let assert Ok(#(first, q)) = queue.pop(q)
  assert first == "a"
  let q = queue.push(q, "d")
  assert queue.to_list(q) == ["b", "c", "d"]
  assert queue.pop(queue.new()) == Error(Nil)
  assert queue.to_list(queue.from_list([1, 2])) == [1, 2]
}

pub fn combine_test() {
  assert combine.combine_all([1, 2, 3, 4], using: combine.sum) == 10
  assert combine.combine_all([1, 2, 3, 4], using: combine.product) == 24
  assert combine.combine_all(["a", "b"], using: combine.text) == "ab"
  assert toolkit.longest_word(["hi", "hello", "hey"]) == "hello"
  assert combine.combine_all([3, 9, 2], using: toolkit.max_combiner()) == 9
}

pub fn alias_test() {
  let inbox = queue.from_list(["x", "y"])
  assert toolkit.unread_count(inbox) == 2
}
