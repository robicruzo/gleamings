import gleam/bit_array

// ANCHOR: literals
pub fn literals() -> List(BitArray) {
  [
    <<1, 2, 3>>,
    <<256:size(16)>>,
    <<256:size(16)-little>>,
    <<-1:size(8)>>,
    <<1.5:float>>,
    <<"hi":utf8>>,
    <<0b101:size(3), 0b11111:size(5)>>,
  ]
}

// ANCHOR_END: literals

// ANCHOR: png
pub type ImageInfo {
  ImageInfo(width: Int, height: Int, bit_depth: Int)
}

/// Read the size of a PNG image from the first bytes of the file.
pub fn png_info(bytes: BitArray) -> Result(ImageInfo, Nil) {
  case bytes {
    <<
      0x89,
      "PNG":utf8,
      0x0D,
      0x0A,
      0x1A,
      0x0A,
      _length:size(32),
      "IHDR":utf8,
      width:size(32),
      height:size(32),
      bit_depth:size(8),
      _rest:bytes,
    >> -> Ok(ImageInfo(width:, height:, bit_depth:))
    _ -> Error(Nil)
  }
}

// ANCHOR_END: png

// ANCHOR: protocol
pub type Message {
  Ping(id: Int)
  Chat(from: String, text: String)
  Move(x: Int, y: Int)
}

pub fn encode(message: Message) -> BitArray {
  case message {
    Ping(id:) -> <<1, id:size(32)>>
    Chat(from:, text:) -> {
      let from = bit_array.from_string(from)
      let text = bit_array.from_string(text)
      <<
        2,
        bit_array.byte_size(from):size(8),
        from:bits,
        bit_array.byte_size(text):size(16),
        text:bits,
      >>
    }
    Move(x:, y:) -> <<3, x:size(16), y:size(16)>>
  }
}

pub fn decode(bytes: BitArray) -> Result(Message, Nil) {
  case bytes {
    <<1, id:size(32)>> -> Ok(Ping(id))
    <<
      2,
      from_length:size(8),
      from:bytes-size(from_length),
      text_length:size(16),
      text:bytes-size(text_length),
    >> ->
      case bit_array.to_string(from), bit_array.to_string(text) {
        Ok(from), Ok(text) -> Ok(Chat(from:, text:))
        _, _ -> Error(Nil)
      }
    <<3, x:size(16)-signed, y:size(16)-signed>> -> Ok(Move(x:, y:))
    _ -> Error(Nil)
  }
}
// ANCHOR_END: protocol
