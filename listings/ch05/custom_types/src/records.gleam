import gleam/int
import gleam/list

// ANCHOR: book
pub type Book {
  Book(title: String, author: String, year: Int, pages: Int)
}

// ANCHOR_END: book

// ANCHOR: construct
pub fn examples() -> List(Book) {
  let sicp =
    Book(
      title: "Structure and Interpretation of Computer Programs",
      author: "Abelson & Sussman",
      year: 1985,
      pages: 657,
    )
  let lyah = Book("Learn You a Haskell", "Miran Lipovača", 2011, 400)
  [sicp, lyah]
}

// ANCHOR_END: construct

// ANCHOR: access
pub fn citation(book: Book) -> String {
  book.author <> " (" <> int.to_string(book.year) <> "). " <> book.title <> "."
}

// ANCHOR_END: access

// ANCHOR: update
pub fn second_edition(book: Book) -> Book {
  Book(..book, year: book.year + 11, pages: book.pages + 100)
}

// ANCHOR_END: update

// ANCHOR: pattern
pub fn is_doorstop(book: Book) -> Bool {
  let Book(pages:, ..) = book
  pages > 600
}

pub fn summary(book: Book) -> String {
  case book {
    Book(year:, ..) if year < 2000 -> "a classic"
    Book(pages:, ..) if pages > 500 -> "a big modern book"
    Book(..) -> "a modern book"
  }
}

// ANCHOR_END: pattern

// ANCHOR: list
pub fn total_pages(books: List(Book)) -> Int {
  books
  |> list.map(fn(book) { book.pages })
  |> int.sum
}
// ANCHOR_END: list
