import gleeunit
import text
import wire.{Chat, ImageInfo, Move, Ping}

pub fn main() -> Nil {
  gleeunit.main()
}

pub fn three_lengths_test() {
  assert text.three_lengths("cafe") == #(4, 4, 4)
  assert text.three_lengths("café") == #(4, 4, 5)
  assert text.three_lengths("👍🏽") == #(1, 2, 8)
}

pub fn text_test() {
  assert text.count_vowels("Functional Programming") == 7
  assert text.strip_scheme("https://gleam.run") == "gleam.run"
  assert text.strip_scheme("ftp://x") == "ftp://x"
  assert text.html_list(["a", "b"]) == "<ul><li>a</li><li>b</li></ul>"
}

pub fn literals_test() {
  assert wire.literals()
    == [
      <<1, 2, 3>>,
      <<1, 0>>,
      <<0, 1>>,
      <<255>>,
      <<63, 248, 0, 0, 0, 0, 0, 0>>,
      <<104, 105>>,
      <<0b10111111>>,
    ]
}

pub fn png_test() {
  let header = <<
    0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A, 0, 0, 0, 13, 73, 72, 68, 82,
    0, 0, 2, 128, 0, 0, 1, 224, 8, 6, 0, 0, 0,
  >>
  assert wire.png_info(header) == Ok(ImageInfo(640, 480, 8))
  assert wire.png_info(<<"GIF89a":utf8>>) == Error(Nil)
}

pub fn protocol_round_trip_test() {
  let messages = [Ping(42), Chat("ana", "héllo"), Move(-3, 7)]
  assert messages == list_decode(messages)
  assert wire.encode(Ping(1)) == <<1, 0, 0, 0, 1>>
  assert wire.decode(<<9, 9, 9>>) == Error(Nil)
  assert wire.decode(<<2, 10, "short":utf8>>) == Error(Nil)
}

fn list_decode(messages: List(wire.Message)) -> List(wire.Message) {
  case messages {
    [] -> []
    [m, ..rest] -> {
      let assert Ok(decoded) = wire.decode(wire.encode(m))
      [decoded, ..list_decode(rest)]
    }
  }
}
