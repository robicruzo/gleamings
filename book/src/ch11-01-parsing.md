# Parsing Without Fear

Parsing is where most real-world bugs live: the input is a string, and
anything can be in a string. Our rule is that **every parser returns a
`Result`**, and nothing downstream ever sees unvalidated text.

## Money

<span class="filename">Filename: src/tally/money.gleam</span>

```gleam
{{#include ../../listings/ch11/tally/src/tally/money.gleam:parse}}
```

<span class="caption">Listing 11-2: Parsing amounts into cents</span>

Walk through it as a series of questions, each answered by a pattern:

- *Is there a sign?* A string prefix pattern strips it off.
- *Is there a decimal point?* Splitting on `"."` gives one part (`"60"`), two
  parts (`"4"`, `"50"`), or something invalid (`"1.2.3"`).
- *How many decimal places?* One (`"12.5"` means 12.50) or two. Three
  would be fractions of a cent, so it's an error.
- *Are the pieces really digits?* We check explicitly, because `int.parse`
  accepts a leading minus sign, and we don't want `"--5"` to parse as 5.

Notice the two `let assert`s in `whole_cents`. We just checked that both
strings are non-empty and all digits, so `int.parse` can't fail. That's a
broken invariant if it ever does, which is exactly the situation Chapter 8
said `let assert` is for, and the `as` message records why we believe it.

Formatting goes the other way, with a little recursion to insert thousands
separators:

```gleam
{{#include ../../listings/ch11/tally/src/tally/money.gleam:format}}
```

<span class="caption">Listing 11-3: Formatting cents for humans</span>

Parsers and formatters come in pairs, and pairs are perfect for tests:

<span class="filename">Filename: test/tally/money_test.gleam</span>

```gleam
{{#include ../../listings/ch11/tally/test/tally/money_test.gleam:money_tests}}
```

<span class="caption">Listing 11-4: Tests for money, with more bad inputs than good ones</span>

## Dates

<span class="filename">Filename: src/tally/date.gleam</span>

```gleam
{{#include ../../listings/ch11/tally/src/tally/date.gleam:date}}
```

<span class="caption">Listing 11-5: Dates that can't be impossible</span>

The nested `case`s are deliberate. Each level answers one question (three
parts? all numbers? plausible month and day? does the day exist in that
month?), and each `False` branch is a distinct way to fail. You could
flatten this with `use` and `result.try`. Try it, and decide which you
find clearer.

`days_in_month` uses an alternative pattern (`4 | 6 | 9 | 11`) and the
leap-year rule from the Chapter 10 exercises.

```gleam
{{#include ../../listings/ch11/tally/src/tally/date.gleam:helpers}}
```

<span class="caption">Listing 11-6: Date helpers, including a multi-key comparison</span>

## CSV fields

Splitting a CSV line on commas works until someone writes
`"Coffee, large"`. Then the quotes matter: a comma inside quotes is part of
the field. This is a classic little **state machine**, and pattern matching on
a list of characters expresses it almost like a table:

<span class="filename">Filename: src/tally/csv.gleam</span>

```gleam
{{#include ../../listings/ch11/tally/src/tally/csv.gleam:csv}}
```

<span class="caption">Listing 11-7: A CSV line parser as a recursive state machine</span>

The state is `(remaining characters, current field, finished fields, are we
inside quotes?)`. Each branch handles one situation, and the patterns read
top to bottom like a spec. The two-character pattern `["\"", "\"", ..rest]`
looks ahead to recognise an escaped quote. In Python you'd write this as a
`for` loop with mutable flags and probably an off-by-one bug or two. Here
every state transition is explicit, and the compiler checks that every
combination of input and state is covered.

<span class="filename">Filename: test/tally/csv_test.gleam</span>

```gleam
{{#include ../../listings/ch11/tally/test/tally/csv_test.gleam:csv_tests}}
```

<span class="caption">Listing 11-8: CSV tests</span>

## Rows

Now combine the pieces. A row is four fields, each validated in turn:

<span class="filename">Filename: src/tally/transaction.gleam</span>

```gleam
{{#include ../../listings/ch11/tally/src/tally/transaction.gleam:parse_row}}
```

<span class="caption">Listing 11-9: Validating a row with `use`</span>

This is Chapter 8's `use` doing what it does best: four steps that can each
fail, written as straight-line code. Each step converts its specific
failure (`Nil`) into a meaningful `Problem` with `replace_error`.

## The whole file

Here's the key design decision: **one bad row shouldn't spoil the whole
file**. So instead of `list.try_map` (which stops at the first error),
`parse_file` keeps the successes *and* the failures:

```gleam
{{#include ../../listings/ch11/tally/src/tally/transaction.gleam:parse_file}}
```

<span class="caption">Listing 11-10: Parsing a file into good rows and numbered errors</span>

A few techniques worth stealing:

- `list.index_map` attaches line numbers *before* anything is filtered, so
  numbers always match the file.
- `string.trim_end` removes trailing `\r` from files saved on Windows.
- The block `{ use fields <- ...; parse_row(fields) }` is an expression.
  Piping its `Result` into `result.map_error(RowError(line_number, _))`
  attaches the line number to whichever error happened inside. That's a
  function capture on a constructor: `RowError(line_number, _)` is a function
  from `Problem` to `RowError`.
- `list.filter_map(results, fn(r) { r })` keeps the `Ok` values. The
  identity function works here because `filter_map` wants a function
  returning a `Result`, and each element already *is* one.

Finally, errors become words, in one place:

```gleam
{{#include ../../listings/ch11/tally/src/tally/transaction.gleam:describe}}
```

<span class="caption">Listing 11-11: One function turns every problem into a message</span>
