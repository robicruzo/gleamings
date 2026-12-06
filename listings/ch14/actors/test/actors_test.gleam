import counter
import gleam/erlang/process
import gleam/list
import gleeunit
import room
import store

pub fn main() -> Nil {
  gleeunit.main()
}

pub fn counter_test() {
  let assert Ok(c) = counter.start()
  counter.increment(c, by: 2)
  counter.increment(c, by: 40)
  assert counter.get(c) == 42
}

pub fn concurrent_increments_test() {
  let assert Ok(c) = counter.start()
  let done = process.new_subject()
  list.each(thousand(), fn(_) {
    process.spawn(fn() {
      counter.increment(c, by: 1)
      process.send(done, Nil)
    })
  })
  list.each(thousand(), fn(_) {
    let assert Ok(Nil) = process.receive(done, 1000)
  })
  assert counter.get(c) == 1000
}

pub fn store_test() {
  let assert Ok(s) = store.start()
  store.put(s, "a", "1")
  store.put(s, "b", "2")
  assert store.get(s, "a") == Ok("1")
  assert store.keys(s) == ["a", "b"]
  store.delete(s, "a")
  assert store.get(s, "a") == Error(Nil)
}

pub fn store_expiry_test() {
  let assert Ok(s) = store.start()
  store.put_for(s, "temp", "x", milliseconds: 30)
  store.put_for(s, "renewed", "old", milliseconds: 30)
  assert store.get(s, "temp") == Ok("x")
  process.sleep(10)
  store.put(s, "renewed", "new")
  process.sleep(60)
  assert store.get(s, "temp") == Error(Nil)
  assert store.get(s, "renewed") == Ok("new")
}

pub fn room_test() {
  let assert Ok(chat) = room.start()
  let ana = process.new_subject()
  let ben = process.new_subject()
  process.send(chat, room.Join("ana", ana))
  process.send(chat, room.Join("ben", ben))
  process.send(chat, room.Say("ana", "hello"))
  assert process.receive(ana, 100) == Ok("ben joined")
  assert process.receive(ana, 100) == Ok("ana: hello")
  assert process.receive(ben, 100) == Ok("ana: hello")
}

fn thousand() -> List(Int) {
  list.repeat(0, 1000)
}
