// ANCHOR: existing
/// Call functions that already exist in Erlang's standard library.
@external(erlang, "lists", "seq")
pub fn seq(from: Int, to: Int) -> List(Int)

@external(erlang, "math", "pi")
pub fn pi() -> Float

// ANCHOR_END: existing

// ANCHOR: own
/// Read an environment variable, implemented in src/ffi_helpers.erl.
@external(erlang, "ffi_helpers", "get_env")
pub fn get_env(name: String) -> Result(String, Nil)

/// How long the BEAM has been running, in milliseconds.
@external(erlang, "ffi_helpers", "uptime")
pub fn uptime() -> Int

// ANCHOR_END: own

// ANCHOR: custom_type
pub type Temperature {
  Celsius(Float)
  Fahrenheit(Float)
}

@external(erlang, "ffi_helpers", "describe")
pub fn describe(temperature: Temperature) -> String
// ANCHOR_END: custom_type
