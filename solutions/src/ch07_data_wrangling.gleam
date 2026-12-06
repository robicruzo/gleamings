//// Chapter 7 exercises: Data Wrangling
////
//// Use `gleam/list`, `gleam/dict`, and `gleam/set` freely now. Most of these
//// are one pipeline each.

import gleam/dict.{type Dict}
import gleam/int
import gleam/list
import gleam/option.{None, Some}
import gleam/order
import gleam/set
import gleam/string

pub type Sale {
  Sale(region: String, product: String, units: Int, price_cents: Int)
}

/// Exercise 7.1
/// Total revenue in cents: the sum of units × price over all sales.
///
pub fn revenue(sales: List(Sale)) -> Int {
  // SOLUTION 7.1: list.map to units * price_cents, then int.sum
  sales
  |> list.map(fn(sale) { sale.units * sale.price_cents })
  |> int.sum
  // END
}

/// Exercise 7.2
/// The distinct products sold in a region, in alphabetical order.
///
pub fn products_in(sales: List(Sale), region: String) -> List(String) {
  // SOLUTION 7.2: filter, map, list.unique, list.sort(string.compare)
  sales
  |> list.filter(fn(sale) { sale.region == region })
  |> list.map(fn(sale) { sale.product })
  |> list.unique
  |> list.sort(string.compare)
  // END
}

/// Exercise 7.3
/// Revenue (in cents) for each region.
///
pub fn revenue_by_region(sales: List(Sale)) -> Dict(String, Int) {
  // SOLUTION 7.3: list.group by region, then dict.map_values with revenue
  sales
  |> list.group(by: fn(sale) { sale.region })
  |> dict.map_values(fn(_region, region_sales) { revenue(region_sales) })
  // END
}

/// Exercise 7.4
/// The single sale with the most units, or Error(Nil) if there are none.
///
/// Hint: `list.max(sales, fn(a, b) { int.compare(a.units, b.units) })`
///
pub fn biggest_sale(sales: List(Sale)) -> Result(Sale, Nil) {
  // SOLUTION 7.4: list.max with a comparison on units
  list.max(sales, fn(a, b) { int.compare(a.units, b.units) })
  // END
}

/// Exercise 7.5
/// Count how often each word appears. Lowercase everything, split on
/// spaces, and ignore empty strings (from double spaces).
///
///     word_counts("the cat  the hat") == dict.from_list([#("the", 2), #("cat", 1), #("hat", 1)])
///
pub fn word_counts(text: String) -> Dict(String, Int) {
  // SOLUTION 7.5: lowercase, split, filter out "", then fold with dict.upsert
  text
  |> string.lowercase
  |> string.split(" ")
  |> list.filter(fn(word) { word != "" })
  |> list.fold(dict.new(), fn(counts, word) {
    dict.upsert(counts, word, fn(existing) {
      case existing {
        Some(n) -> n + 1
        None -> 1
      }
    })
  })
  // END
}

/// Exercise 7.6
/// The `n` most common words with their counts, most common first.
/// Break ties alphabetically.
///
///     top_words("b a b c a b", 2) == [#("b", 3), #("a", 2)]
///
pub fn top_words(text: String, n: Int) -> List(#(String, Int)) {
  // SOLUTION 7.6: word_counts, dict.to_list, sort with order.break_tie, list.take
  text
  |> word_counts
  |> dict.to_list
  |> list.sort(fn(a, b) {
    int.compare(b.1, a.1)
    |> order.break_tie(string.compare(a.0, b.0))
  })
  |> list.take(n)
  // END
}

pub type Person {
  Person(name: String, age: Int)
}

/// Exercise 7.7
/// Sort people oldest first; people of the same age in alphabetical order.
///
pub fn sort_people(people: List(Person)) -> List(Person) {
  // SOLUTION 7.7: compare b.age with a.age, break ties by name
  list.sort(people, fn(a, b) {
    int.compare(b.age, a.age)
    |> order.break_tie(string.compare(a.name, b.name))
  })
  // END
}

/// Exercise 7.8
/// Group words that are anagrams of each other.
/// Each group is sorted alphabetically, and the groups are sorted by their
/// first word.
///
///     group_anagrams(["listen", "google", "silent", "enlist", "gogole"])
///     == [["enlist", "listen", "silent"], ["gogole", "google"]]
///
/// Hint: two words are anagrams if their sorted letters are equal.
///
pub fn group_anagrams(words: List(String)) -> List(List(String)) {
  // SOLUTION 7.8: group by sorted graphemes, sort each group, sort the groups
  words
  |> list.group(by: fn(word) {
    word
    |> string.to_graphemes
    |> list.sort(string.compare)
    |> string.concat
  })
  |> dict.values
  |> list.map(list.sort(_, string.compare))
  |> list.sort(fn(a, b) {
    case a, b {
      [x, ..], [y, ..] -> string.compare(x, y)
      _, _ -> order.Eq
    }
  })
  // END
}

/// Exercise 7.9
/// The elements that appear in both lists, without duplicates, sorted.
///
pub fn common(a: List(Int), b: List(Int)) -> List(Int) {
  // SOLUTION 7.9: set.intersection of two set.from_list, then sort
  set.intersection(set.from_list(a), set.from_list(b))
  |> set.to_list
  |> list.sort(int.compare)
  // END
}

/// Exercise 7.10
/// Split scores into #(passed, failed), keeping the original order.
/// A score passes if it is at least `pass_mark`.
///
pub fn split_results(
  scores: List(Int),
  pass_mark: Int,
) -> #(List(Int), List(Int)) {
  // SOLUTION 7.10: list.partition
  list.partition(scores, fn(score) { score >= pass_mark })
  // END
}
