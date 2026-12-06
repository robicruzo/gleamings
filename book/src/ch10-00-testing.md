# Testing Like You Mean It

Gleam's type system catches a lot: typos, type mismatches, missing cases,
unhandled errors. It can't tell you that your tax calculation uses the
wrong rate, or that "IIII" shouldn't count as a valid Roman numeral. That's
what tests are for.

The good news is that functional code is unusually easy to test. Pure
functions need no setup, no mocks, and no teardown: call them with some
values and check what comes back. This chapter shows how to test well:
test-first development, table-driven tests, testing errors, and a taste of
property-based testing.

## The tools, again

You met everything in Chapter 1:

- test files live in `test/` and their module names end in `_test`;
- each public function whose name ends in `_test` is a test;
- a test fails if it crashes, and `assert`, `let assert`, and `panic` are how you
  make it crash on purpose.

That really is the whole framework. gleeunit has no fixtures, no special
matchers, and no inheritance. Everything else in this chapter is technique.

## Test-driven development, by example

**TDD** is a loop:

1. **Red**: write a small test for behaviour that doesn't exist yet. Run it
   and watch it fail.
2. **Green**: write the simplest code that makes it pass.
3. **Refactor**: clean up, with the tests as a safety net.

Watching the test fail first matters. It proves the test can fail, so that
when it passes you know it's checking something.

Let's build a Roman numeral converter this way.

### Red

Start with a stub and one test:

<span class="filename">Filename: src/roman.gleam</span>

```gleam
{{#include ../../listings/ch10/01_red/src/roman.gleam}}
```

<span class="filename">Filename: test/roman_test.gleam</span>

```gleam
{{#include ../../listings/ch10/01_red/test/roman_test.gleam}}
```

<span class="caption">Listing 10-1: The first test, and a stub that can't pass it</span>

```console
$ gleam test
```

```text
{{#include ../../listings/ch10/01_red/output.txt}}
```

Red, as planned. `assert` on a comparison shows you both sides, so you can
see what you got (`left`) and what you wanted (`right`) without adding any
print statements.

### Green

"The simplest code that passes" would be `"I"`. Doing exactly that, then
adding tests for 2, 3, 4, and 5 one at a time and generalising only when a
test forces you, is a great exercise. Try it! Here's where that process ends
up, with the tests grown into a **table**:

<span class="filename">Filename: test/roman_test.gleam</span>

```gleam
{{#include ../../listings/ch10/02_green/test/roman_test.gleam:all}}
```

<span class="caption">Listing 10-2: A table-driven test</span>

<span class="filename">Filename: src/roman.gleam</span>

```gleam
{{#include ../../listings/ch10/02_green/src/roman.gleam:all}}
```

<span class="caption">Listing 10-3: A greedy converter that passes every case</span>

A **table-driven test** keeps the cases as data and runs the same check over
each. Adding a case is one line. When a case fails, `assert` prints the
values involved, so you can tell which row broke.

The algorithm is greedy: take the largest numeral that fits, subtract it,
repeat. The trick that makes it simple is putting the subtractive pairs
(`CM`, `XC`, `IV`...) into the table as if they were single numerals.

### Refactor, and new questions

Writing tests forces you to ask questions the code didn't. What's
`to_roman(0)`? Romans had no zero. What about 4000, or -5? The greedy
algorithm happily returns `""` for 0, which is wrong but *looks* like an
answer. That's exactly the kind of bug Chapter 8 taught you to rule out:
make the failure explicit in the type.

<span class="filename">Filename: src/roman.gleam</span>

```gleam
{{#include ../../listings/ch10/03_final/src/roman.gleam:to_roman}}
```

<span class="caption">Listing 10-4: Out-of-range input is now an `Error`</span>

And of course we want the reverse direction:

```gleam
{{#include ../../listings/ch10/03_final/src/roman.gleam:from_roman}}
```

<span class="caption">Listing 10-5: Parsing, with a round-trip check for canonical form</span>

`from_roman` uses a neat trick: parse greedily (which accepts sloppy input
like "IIII"), then convert the result *back* and check that we get the
original text. Only canonical numerals survive the round trip.

## Testing the unhappy paths

The final tests use `use` with `list.each` to iterate over the cases, which
reads nicely:

<span class="filename">Filename: test/roman_test.gleam</span>

```gleam
{{#include ../../listings/ch10/03_final/test/roman_test.gleam:examples}}
```

<span class="caption">Listing 10-6: Example tables in both directions</span>

```gleam
{{#include ../../listings/ch10/03_final/test/roman_test.gleam:errors}}
```

<span class="caption">Listing 10-7: Errors are values, so testing them is just equality</span>

Since errors are ordinary values, testing them is no different from testing
successes. There's no `pytest.raises` and no special syntax. In real
projects, **write at least as many tests for the error cases as for the
happy path**, because that's where the bugs live.

## Properties: testing every input at once

Examples check the cases you thought of. **Properties** check rules that
should hold for *every* input. For Roman numerals there are two good ones:

- converting to Roman and back gives the original number;
- no valid numeral repeats a symbol four times in a row.

The input space is small enough (1–3999) to just check all of it:

```gleam
{{#include ../../listings/ch10/03_final/test/roman_test.gleam:properties}}
```

<span class="caption">Listing 10-8: Exhaustive property tests</span>

`int.range(from: 1, to: 4000, with: Nil, run: f)` calls `f` for every number
from 1 to 3999, threading an accumulator we don't need (`Nil`), and `use`
makes it read like a loop. Those two tests check 8,000 facts in a fraction of
a second.

When the input space is too large to enumerate, **property-based testing**
libraries generate hundreds of random inputs and, when one fails, *shrink* it
to the smallest failing example. The [`qcheck`](https://hexdocs.pm/qcheck/)
package does this for Gleam. Round-trip properties ("parse then print gives
the original") and invariant properties ("the output is always sorted")
are the two most productive kinds to look for.

## Organising tests

- **Mirror the source tree.** `src/app/parser.gleam` is tested by
  `test/app/parser_test.gleam`.
- **Name tests after behaviour**, not functions: `out_of_range_test` says
  more than `to_roman_test_2`.
- **Test through the public API.** If a private helper is complicated enough
  to need its own tests, maybe it wants to be its own module.
- **Keep the core pure** (Chapter 2's functional core, imperative shell). Test
  the pure core thoroughly; keep the shell so thin that a quick manual run
  covers it.
- **Snapshot tests** are useful for large outputs like rendered HTML, reports,
  or error messages. The [`birdie`](https://hexdocs.pm/birdie/) package
  records an output once, then fails if it ever changes until you review
  and accept the change.

## Summary

- A test is a public `_test` function that fails by crashing; `assert` shows
  both sides of a failed comparison.
- TDD: red (watch it fail), green (simplest passing code), refactor.
- Tables of cases plus `list.each` keep tests short and easy to extend.
- Errors are values, so test them with plain equality, and test them a lot.
- Properties check rules over many inputs; enumerate small domains, use
  `qcheck` for large ones.

## Exercises

```console
$ ./gleamings 10
```

Four classic TDD katas: leap years, word wrapping, duration parsing
(`"1h30m"`), and bowling scores. The given tests are the spec. Make them
pass **one assertion at a time**: comment out all but the first assertion in
a test, make it pass, uncomment the next. Then write your own tests for edge
cases the given ones miss, in a new file like
`exercises/test/my_ch10_test.gleam`, and run them with `gleam test` inside
`exercises/`.

## Rate yourself

<div class="skill-check" data-skill="testing"></div>

## Review

<details class="predict">
<summary>From Chapter 9: what problem do opaque types with smart constructors solve?</summary>

They make it impossible for other modules to build invalid values. The only
way to get one is through a function that validates, so every value of the
type in the program is known to be valid, and the representation can change
without breaking callers.

</details>

<details class="predict">
<summary>From Chapter 9: Gleam has no interfaces or type classes. How does <code>list.sort</code> know how to compare things?</summary>

You pass it a comparison function, `fn(a, a) -> Order`. Behaviour is passed
explicitly as a function, or as a record of functions when there's more than
one.

</details>

<details class="predict">
<summary>From Chapter 7: what does <code>list.group(rows, by: f)</code> return?</summary>

A `Dict` mapping each key `f(row)` to the list of rows with that key.

</details>
