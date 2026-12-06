import ch12_bits.{Packet} as ex

pub fn ex01_is_palindrome_test() {
  assert ex.is_palindrome("A man, a plan, a canal: Panama!")
  assert ex.is_palindrome("racecar")
  assert ex.is_palindrome("")
  assert !ex.is_palindrome("Gleam")
}

pub fn ex02_caesar_test() {
  assert ex.caesar("Hello, World!", 3) == "Khoor, Zruog!"
  assert ex.caesar("abc", -1) == "zab"
  assert ex.caesar("xyz", 29) == "abc"
  assert ex.caesar("café 123", 1) == "dbgé 123"
}

pub fn ex03_utf8_size_test() {
  assert ex.utf8_size("café") == 5
  assert ex.utf8_size("") == 0
  assert ex.utf8_size("👍") == 4
}

pub fn ex04_parse_rgb_test() {
  assert ex.parse_rgb(<<255, 128, 0>>) == Ok(#(255, 128, 0))
  assert ex.parse_rgb(<<1, 2>>) == Error(Nil)
  assert ex.parse_rgb(<<1, 2, 3, 4>>) == Error(Nil)
}

pub fn ex05_hex_colour_test() {
  assert ex.hex_colour(#(255, 128, 0)) == "#FF8000"
  assert ex.hex_colour(#(0, 0, 0)) == "#000000"
}

pub fn ex06_decode_packet_test() {
  assert ex.decode_packet(<<2:4, 1:1, 0:3, 0, 2, "hi":utf8>>)
    == Ok(Packet(2, True, <<"hi":utf8>>))
  assert ex.decode_packet(<<15:4, 0:1, 0:3, 0, 0>>)
    == Ok(Packet(15, False, <<>>))
  assert ex.decode_packet(<<2:4, 1:1, 0:3, 0, 5, "hi":utf8>>) == Error(Nil)
  assert ex.decode_packet(<<2:4, 1:1, 0:3, 0, 1, "hi":utf8>>) == Error(Nil)
}

pub fn ex07_sum_u16_test() {
  assert ex.sum_u16(<<0, 1, 1, 0>>) == Ok(257)
  assert ex.sum_u16(<<>>) == Ok(0)
  assert ex.sum_u16(<<255, 255, 0, 1>>) == Ok(65_536)
  assert ex.sum_u16(<<0, 1, 2>>) == Error(Nil)
}
