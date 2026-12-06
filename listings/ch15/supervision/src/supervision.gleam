// ANCHOR: main
import app
import fragile
import gleam/erlang/process
import gleam/int
import gleam/io

pub fn main() -> Nil {
  let name = process.new_name("fragile_worker")
  let assert Ok(_supervisor) = app.start(name)
  let worker = process.named_subject(name)

  io.println("100 / 4 = " <> int.to_string(fragile.divide(worker, 4)))
  io.println("100 / 5 = " <> int.to_string(fragile.divide(worker, 5)))
  io.println("handled so far: " <> int.to_string(fragile.handled(worker)))

  io.println("sending a zero...")
  fragile.divide_and_forget(worker, 0)
  process.sleep(50)

  io.println("100 / 10 = " <> int.to_string(fragile.divide(worker, 10)))
  io.println("handled so far: " <> int.to_string(fragile.handled(worker)))
}
// ANCHOR_END: main
