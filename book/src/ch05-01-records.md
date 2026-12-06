# Records

## Defining a record

<span class="filename">Filename: src/records.gleam</span>

```gleam
{{#include ../../listings/ch05/custom_types/src/records.gleam:book}}
```

<span class="caption">Listing 5-1: A record type</span>

This defines two things that share a name:

- a **type** called `Book`, which you use in annotations (`fn f(b: Book)`);
- a **constructor** called `Book`, a function that takes a title, author,
  year, and page count, and returns a `Book` value.

They live in different namespaces. In a type annotation, `Book` means the
type; in an expression, it means the constructor. Type and constructor names
are always `UpperCamelCase`; functions and variables are always
`snake_case`.

## Building records

```gleam
{{#include ../../listings/ch05/custom_types/src/records.gleam:construct}}
```

<span class="caption">Listing 5-2: Constructing records, with and without labels</span>

The field names double as labels, so you can pass them by name, in any
order, or positionally. Use labels whenever fields share a type: it's easy
to swap `year` and `pages` by accident if you don't.

## Reading fields

```gleam
{{#include ../../listings/ch05/custom_types/src/records.gleam:access}}
```

<span class="caption">Listing 5-3: Field access with `.`</span>

`book.author` works the way you'd expect. There are no methods: functions
that operate on a `Book` are ordinary functions that take a `Book` as their
(usually first) argument, so they pipe nicely: `book |> citation`.

## "Changing" a record

Records are immutable, like everything else. To get a record with one field
different, use the **record update** syntax:

```gleam
{{#include ../../listings/ch05/custom_types/src/records.gleam:update}}
```

<span class="caption">Listing 5-4: Record update builds a modified copy</span>

`Book(..book, year: ...)` means "a new `Book` with all the fields of `book`,
except these". The original `book` is untouched. It's Python's
`dataclasses.replace(book, year=...)`, built into the syntax.

## Matching on records

Patterns can look inside records. These two functions take a `Book` apart
in different ways:

```gleam
{{#include ../../listings/ch05/custom_types/src/records.gleam:pattern}}
```

<span class="caption">Listing 5-5: Destructuring records in `let` and `case`</span>

`Book(pages:, ..)` matches any `Book`, binds its `pages` field to a variable
called `pages`, and ignores the rest (`..`). `pages:` is shorthand for
`pages: pages`, just like the label shorthand in Chapter 4.

In `summary`, each branch has a **guard** (`if year < 2000`), so branches are
tried in order until one's pattern *and* guard both match. The last branch,
`Book(..)`, matches every book, which is what makes the `case` exhaustive.

## Records in collections

Records really pay off once you have a lot of them:

```gleam
{{#include ../../listings/ch05/custom_types/src/records.gleam:list}}
```

<span class="caption">Listing 5-6: A list of records, piped through `list.map`</span>

If you're used to data frames, a `List(Book)` is a table where each row is a
`Book` and each field is a column, except that the columns have
compiler-checked types and names. Misspell `book.pagse` and the compiler tells
you, instead of `KeyError` at 2am. Chapter 7 does serious data wrangling in
exactly this style.

<details class="predict">
<summary>Predict: is <code>Book("A", "B", 2000, 10) == Book("A", "B", 2000, 10)</code> true?</summary>

<span class="answer-label">Answer:</span> Yes. Equality is structural for all
values, including records: two records are equal when they have the same
constructor and equal fields. You never need to write an `__eq__` method.

</details>
