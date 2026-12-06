import gleam/dict.{type Dict}
import gleam/list
import gleam/option
import gleam/string
import parallel

// ANCHOR: wordcount
/// Count words in one document. Pure, and the same as Chapter 7.
pub fn count_words(text: String) -> Dict(String, Int) {
  text
  |> string.lowercase
  |> string.split(" ")
  |> list.filter(fn(word) { word != "" })
  |> list.fold(dict.new(), fn(counts, word) {
    dict.upsert(counts, word, fn(existing) {
      case existing {
        option.Some(n) -> n + 1
        option.None -> 1
      }
    })
  })
}

/// Map: count each document in its own process. Reduce: merge the counts.
pub fn count_all(documents: List(String)) -> Dict(String, Int) {
  documents
  |> parallel.map(count_words)
  |> list.fold(dict.new(), fn(total, counts) {
    dict.combine(total, counts, fn(a, b) { a + b })
  })
}
// ANCHOR_END: wordcount
