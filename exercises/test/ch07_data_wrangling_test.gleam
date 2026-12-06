import ch07_data_wrangling.{Person, Sale} as ex
import gleam/dict

fn sales() {
  [
    Sale("north", "tea", 10, 300),
    Sale("south", "coffee", 4, 450),
    Sale("north", "coffee", 6, 450),
    Sale("north", "tea", 2, 300),
    Sale("east", "cake", 1, 600),
  ]
}

pub fn ex01_revenue_test() {
  assert ex.revenue(sales()) == 3000 + 1800 + 2700 + 600 + 600
  assert ex.revenue([]) == 0
}

pub fn ex02_products_in_test() {
  assert ex.products_in(sales(), "north") == ["coffee", "tea"]
  assert ex.products_in(sales(), "west") == []
}

pub fn ex03_revenue_by_region_test() {
  assert ex.revenue_by_region(sales())
    == dict.from_list([#("north", 6300), #("south", 1800), #("east", 600)])
}

pub fn ex04_biggest_sale_test() {
  assert ex.biggest_sale(sales()) == Ok(Sale("north", "tea", 10, 300))
  assert ex.biggest_sale([]) == Error(Nil)
}

pub fn ex05_word_counts_test() {
  assert ex.word_counts("the cat  the hat")
    == dict.from_list([#("the", 2), #("cat", 1), #("hat", 1)])
  assert ex.word_counts("The THE the") == dict.from_list([#("the", 3)])
  assert ex.word_counts("") == dict.new()
}

pub fn ex06_top_words_test() {
  assert ex.top_words("b a b c a b", 2) == [#("b", 3), #("a", 2)]
  assert ex.top_words("z y x", 2) == [#("x", 1), #("y", 1)]
}

pub fn ex07_sort_people_test() {
  assert ex.sort_people([
      Person("Cy", 30),
      Person("Al", 40),
      Person("Bo", 30),
      Person("Di", 25),
    ])
    == [Person("Al", 40), Person("Bo", 30), Person("Cy", 30), Person("Di", 25)]
}

pub fn ex08_group_anagrams_test() {
  assert ex.group_anagrams(["listen", "google", "silent", "enlist", "gogole"])
    == [["enlist", "listen", "silent"], ["gogole", "google"]]
  assert ex.group_anagrams([]) == []
}

pub fn ex09_common_test() {
  assert ex.common([5, 1, 3, 3, 7], [3, 7, 9, 7]) == [3, 7]
  assert ex.common([1], [2]) == []
}

pub fn ex10_split_results_test() {
  assert ex.split_results([70, 40, 90, 55], 60) == #([70, 90], [40, 55])
}
