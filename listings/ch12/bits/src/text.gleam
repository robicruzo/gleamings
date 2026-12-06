import gleam/bit_array
import gleam/list
import gleam/string
import gleam/string_tree

// ANCHOR: three_lengths
pub fn three_lengths(text: String) -> #(Int, Int, Int) {
  #(
    string.length(text),
    list.length(string.to_utf_codepoints(text)),
    bit_array.byte_size(bit_array.from_string(text)),
  )
}

// ANCHOR_END: three_lengths

// ANCHOR: pop
pub fn count_vowels(text: String) -> Int {
  count_vowels_loop(string.lowercase(text), 0)
}

fn count_vowels_loop(text: String, count: Int) -> Int {
  case string.pop_grapheme(text) {
    Error(Nil) -> count
    Ok(#(char, rest)) ->
      case char {
        "a" | "e" | "i" | "o" | "u" -> count_vowels_loop(rest, count + 1)
        _ -> count_vowels_loop(rest, count)
      }
  }
}

// ANCHOR_END: pop

// ANCHOR: prefix
pub fn strip_scheme(url: String) -> String {
  case url {
    "https://" <> rest | "http://" <> rest -> rest
    _ -> url
  }
}

// ANCHOR_END: prefix

// ANCHOR: tree
pub fn html_list(items: List(String)) -> String {
  items
  |> list.fold(string_tree.from_string("<ul>"), fn(tree, item) {
    tree
    |> string_tree.append("<li>")
    |> string_tree.append(item)
    |> string_tree.append("</li>")
  })
  |> string_tree.append("</ul>")
  |> string_tree.to_string
}
// ANCHOR_END: tree
