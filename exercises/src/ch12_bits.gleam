//// Chapter 12 exercises: Strings, Bits, and Bytes

import gleam/bit_array
import gleam/list
import gleam/string

/// Exercise 12.1
/// Is the text a palindrome, ignoring case and anything that isn't a letter?
///
///     is_palindrome("A man, a plan, a canal: Panama!") == True
///
/// Hint: a grapheme is a letter if its lowercase and uppercase forms differ.
///
pub fn is_palindrome(text: String) -> Bool {
  todo as "12.1: keep only letters (lowercased), compare with the reverse"
}

/// Exercise 12.2
/// Caesar cipher: shift each ASCII letter by `shift` places, wrapping around
/// the alphabet and keeping its case. Leave every other character alone.
///
///     caesar("Hello, World!", 3) == "Khoor, Zruog!"
///     caesar("abc", -1) == "zab"
///
/// Hint: `string.to_utf_codepoints`, `string.utf_codepoint_to_int`, and
/// `string.utf_codepoint` (which returns a Result).
///
pub fn caesar(text: String, shift: Int) -> String {
  todo as "12.2: map codepoints; for 65..90 and 97..122 rotate within the alphabet"
}

/// Exercise 12.3
/// How many bytes does this text take up when encoded as UTF-8?
///
///     utf8_size("café") == 5
///
pub fn utf8_size(text: String) -> Int {
  todo as "12.3: bit_array.from_string then bit_array.byte_size"
}

/// Exercise 12.4
/// Read exactly three bytes as an RGB colour.
///
///     parse_rgb(<<255, 128, 0>>) == Ok(#(255, 128, 0))
///     parse_rgb(<<1, 2>>) == Error(Nil)
///
pub fn parse_rgb(bytes: BitArray) -> Result(#(Int, Int, Int), Nil) {
  todo as "12.4: case bytes { <<r, g, b>> -> ... }"
}

/// Exercise 12.5
/// Format an RGB colour as a hex string like "#FF8000".
/// Each component is 0..255.
///
/// Hint: build a bit array and use `bit_array.base16_encode`.
///
pub fn hex_colour(colour: #(Int, Int, Int)) -> String {
  todo as "12.5: \"#\" <> bit_array.base16_encode(<<r, g, b>>)"
}

pub type Packet {
  Packet(version: Int, urgent: Bool, payload: BitArray)
}

/// Exercise 12.6
/// Decode a packet with this layout:
///   - 4 bits: version
///   - 1 bit: urgent flag (1 = True)
///   - 3 bits: unused
///   - 16 bits: payload length in bytes (big-endian)
///   - the payload itself: exactly that many bytes, nothing after it
///
///     decode_packet(<<2:4, 1:1, 0:3, 0, 2, "hi":utf8>>) == Ok(Packet(2, True, <<"hi":utf8>>))
///
pub fn decode_packet(bits: BitArray) -> Result(Packet, Nil) {
  todo as "12.6: <<version:size(4), urgent:size(1), _:size(3), length:size(16), payload:bytes-size(length)>>"
}

/// Exercise 12.7
/// The bit array holds a sequence of unsigned 16-bit big-endian numbers.
/// Add them up. If the length isn't a whole number of 16-bit values, return
/// Error(Nil).
///
///     sum_u16(<<0, 1, 1, 0>>) == Ok(257)     // 1 + 256
///     sum_u16(<<>>) == Ok(0)
///     sum_u16(<<0, 1, 2>>) == Error(Nil)
///
/// Hint: recurse with the pattern `<<n:size(16), rest:bits>>`.
///
pub fn sum_u16(bits: BitArray) -> Result(Int, Nil) {
  todo as "12.7: a recursive helper carrying the running total"
}
