import gleam/io
import records
import shapes

pub fn main() -> Nil {
  let assert [sicp, ..] = records.examples()
  io.println(records.citation(sicp))
  io.println(shapes.describe(shapes.Rectangle(2.0, 2.0)))
}
