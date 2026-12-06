import gleam/int

// ANCHOR: let_assert
pub const default_port = "8080"

pub fn port() -> Int {
  let assert Ok(port) = int.parse(default_port)
    as "default_port must be a valid integer"
  port
}
// ANCHOR_END: let_assert
