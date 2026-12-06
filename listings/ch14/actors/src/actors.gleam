import counter
import gleam/erlang/process
import gleam/int
import gleam/io
import gleam/list
import room
import store

pub fn main() -> Nil {
  let assert Ok(c) = counter.start()
  list.each([1, 2, 3, 4], fn(n) { counter.increment(c, by: n) })
  io.println("counter: " <> int.to_string(counter.get(c)))

  let assert Ok(s) = store.start()
  store.put(s, "language", "Gleam")
  store.put_for(s, "otp", "one-time password", milliseconds: 50)
  io.println("before: " <> string_list(store.keys(s)))
  process.sleep(100)
  io.println("after:  " <> string_list(store.keys(s)))

  let assert Ok(chat) = room.start()
  let ana = process.new_subject()
  let ben = process.new_subject()
  process.send(chat, room.Join("ana", ana))
  process.send(chat, room.Join("ben", ben))
  process.send(chat, room.Say("ben", "hi ana!"))
  process.send(chat, room.Leave("ben"))
  print_inbox("ana", ana)
}

fn string_list(items: List(String)) -> String {
  "[" <> list.fold(items, "", fn(acc, s) { acc <> " " <> s }) <> " ]"
}

fn print_inbox(name: String, inbox: process.Subject(String)) -> Nil {
  case process.receive(inbox, within: 100) {
    Ok(line) -> {
      io.println(name <> " sees: " <> line)
      print_inbox(name, inbox)
    }
    Error(Nil) -> Nil
  }
}
