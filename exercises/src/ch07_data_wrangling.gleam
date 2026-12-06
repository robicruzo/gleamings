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
  todo as "7.1: list.map to units * price_cents, then int.sum"
}

/// Exercise 7.2
/// The distinct products sold in a region, in alphabetical order.
///
pub fn products_in(sales: List(Sale), region: String) -> List(String) {
  todo as "7.2: filter, map, list.unique, list.sort(string.compare)"
}

/// Exercise 7.3
/// Revenue (in cents) for each region.
///
pub fn revenue_by_region(sales: List(Sale)) -> Dict(String, Int) {
  todo as "7.3: list.group by region, then dict.map_values with revenue"
}

/// Exercise 7.4
/// The single sale with the most units, or Error(Nil) if there are none.
///
/// Hint: `list.max(sales, fn(a, b) { int.compare(a.units, b.units) })`
///
pub fn biggest_sale(sales: List(Sale)) -> Result(Sale, Nil) {
  todo as "7.4: list.max with a comparison on units"
}

/// Exercise 7.5
/// Count how often each word appears. Lowercase everything, split on
/// spaces, and ignore empty strings (from double spaces).
///
///     word_counts("the cat  the hat") == dict.from_list([#("the", 2), #("cat", 1), #("hat", 1)])
///
pub fn word_counts(text: String) -> Dict(String, Int) {
  todo as "7.5: lowercase, split, filter out \"\", then fold with dict.upsert"
}

/// Exercise 7.6
/// The `n` most common words with their counts, most common first.
/// Break ties alphabetically.
///
///     top_words("b a b c a b", 2) == [#("b", 3), #("a", 2)]
///
pub fn top_words(text: String, n: Int) -> List(#(String, Int)) {
  todo as "7.6: word_counts, dict.to_list, sort with order.break_tie, list.take"
}

pub type Person {
  Person(name: String, age: Int)
}

/// Exercise 7.7
/// Sort people oldest first; people of the same age in alphabetical order.
///
pub fn sort_people(people: List(Person)) -> List(Person) {
  todo as "7.7: compare b.age with a.age, break ties by name"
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
  todo as "7.8: group by sorted graphemes, sort each group, sort the groups"
}

/// Exercise 7.9
/// The elements that appear in both lists, without duplicates, sorted.
///
pub fn common(a: List(Int), b: List(Int)) -> List(Int) {
  todo as "7.9: set.intersection of two set.from_list, then sort"
}

/// Exercise 7.10
/// Split scores into #(passed, failed), keeping the original order.
/// A score passes if it is at least `pass_mark`.
///
pub fn split_results(
  scores: List(Int),
  pass_mark: Int,
) -> #(List(Int), List(Int)) {
  todo as "7.10: list.partition"
}
