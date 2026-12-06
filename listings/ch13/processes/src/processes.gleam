import basics
import counter
import gleam/int
import gleam/io
import many
import monitoring

pub fn main() -> Nil {
  io.println(basics.first_process())

  let c = counter.start()
  counter.increment(c, by: 5)
  counter.increment(c, by: 10)
  io.println("Counter: " <> int.to_string(counter.get(c)))
  counter.stop(c)

  io.println(
    "Sum of squares from 100,000 processes: "
    <> int.to_string(many.sum_of_squares(100_000)),
  )

  io.println(monitoring.watch_a_crash())
}
