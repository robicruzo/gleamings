import gleam/io
import runs

pub fn main() -> Nil {
  io.println(runs.report(runs.log))
}
