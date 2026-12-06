//// Chapter 3 exercises: Values Don't Change

import gleam/int
import gleam/string

/// Exercise 3.1
/// Tidy up a name typed by a user: trim the whitespace, lowercase it, then
/// capitalise the first letter. Try writing it as three shadowed `let`s.
///
///     normalise_name("  aDA lOVELACE ") == "Ada lovelace"
///
pub fn normalise_name(raw: String) -> String {
  todo as "3.1: let name = ...; let name = ...; (string.trim, string.lowercase, string.capitalise)"
}

/// Exercise 3.2
/// Split a full name at the first space into a #(first, rest) pair.
/// If there is no space, the whole thing is the first name and the rest is "".
///
///     split_name("Ada King Lovelace") == #("Ada", "King Lovelace")
///     split_name("Cher") == #("Cher", "")
///
/// Hint: `string.split_once(full, " ")` returns `Ok(#(before, after))` or
/// `Error(Nil)`. Use a `case` to handle both.
///
pub fn split_name(full: String) -> #(String, String) {
  todo as "3.2: case string.split_once(full, \" \") { Ok(pair) -> ... Error(Nil) -> ... }"
}

/// Exercise 3.3
/// Rotate a triple one step to the left. Use a destructuring `let`.
///
///     rotate(#(1, 2, 3)) == #(2, 3, 1)
///
pub fn rotate(triple: #(a, a, a)) -> #(a, a, a) {
  todo as "3.3: let #(a, b, c) = triple"
}

/// Exercise 3.4
/// Return a NEW cart with `item` added at the front. The test also checks
/// that the original cart is unchanged (it can't be anything else!).
///
pub fn add_to_cart(cart: List(String), item: String) -> List(String) {
  todo as "3.4: [item, ..cart]"
}

/// Exercise 3.5
/// Format a number of seconds as a clock: hours:minutes:seconds, with
/// minutes and seconds always two digits.
///
///     clock(3725) == "1:02:05"
///     clock(59) == "0:00:59"
///
/// Hint: `/` and `%` on Ints, and `string.pad_start(text, 2, "0")`.
/// Build it from several small `let` bindings.
///
pub fn clock(total_seconds: Int) -> String {
  todo as "3.5: hours = total / 3600, minutes = total % 3600 / 60, seconds = total % 60"
}

/// Exercise 3.6
/// Bump a semantic version #(major, minor, patch).
///
///     bump(#(1, 4, 2), "major") == #(2, 0, 0)
///     bump(#(1, 4, 2), "minor") == #(1, 5, 0)
///     bump(#(1, 4, 2), "patch") == #(1, 4, 3)
///     bump(#(1, 4, 2), "banana") == #(1, 4, 2)   // unknown: unchanged
///
pub fn bump(version: #(Int, Int, Int), part: String) -> #(Int, Int, Int) {
  todo as "3.6: destructure the version, then case on `part`"
}
