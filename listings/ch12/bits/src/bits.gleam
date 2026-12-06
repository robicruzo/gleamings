import gleam/bit_array
import gleam/io
import wire

pub fn main() -> Nil {
  let bytes = wire.encode(wire.Chat(from: "ana", text: "hi!"))
  io.println(bit_array.inspect(bytes))
  io.println(bit_array.base16_encode(bytes))
  io.println(bit_array.base64_encode(bytes, True))
}
