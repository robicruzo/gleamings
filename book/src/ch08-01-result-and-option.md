# `Result` and `Option`

## `Result`

`Result` is an ordinary custom type from the standard library, defined like
this:

```gleam
pub type Result(value, error) {
  Ok(value)
  Error(error)
}
```

It's generic in both the success type and the error type. A function that
divides safely:

<span class="filename">Filename: src/results.gleam</span>

```gleam
{{#include ../../listings/ch08/errors/src/results.gleam:basic}}
```

<span class="caption">Listing 8-1: Returning and handling a `Result`</span>

The type `Result(Int, String)` tells every caller, without reading the
code: "you'll get an Int, or a String explaining why not." And because
`case` must be exhaustive, a caller *can't* forget to handle the error.

You also can't pretend a `Result` is the value inside it:

```gleam,does_not_compile
{{#include ../../listings/ch08/broken/unused_result/src/errors.gleam}}
```

```text
{{#include ../../listings/ch08/broken/unused_result/output.txt}}
```

This is the opposite of Python's `None` problem. In Python, a function that
sometimes returns `None` looks exactly like one that never does, until
`None * 2` raises `TypeError` somewhere far from the cause. In Gleam, the
maybe-missing-ness is in the type, and the compiler makes you unwrap it.

## Good error types

`Error(Nil)` says only "it failed". That's fine for something like
`int.parse`, where there's only one way to fail. When a function can fail
in several ways, give the error a custom type so callers can tell the cases
apart:

```gleam
{{#include ../../listings/ch08/errors/src/results.gleam:error_type}}
```

<span class="caption">Listing 8-2: An error type with one variant per failure</span>

This is Chapter 5's "make illegal states unrepresentable", applied to
failures. Each variant carries exactly the information needed to explain
it. Turning errors into human-readable text happens in one place
(`explain`), at the edge of the program, not scattered through the logic.
Strings make poor error types beyond small scripts: callers can't match on
them reliably, and they mix "what went wrong" with "how to say it".

## The `result` module

You'll write `case` on Results a lot, but for the common shapes there are
helpers in `gleam/result`:

```gleam
{{#include ../../listings/ch08/errors/src/results.gleam:helpers}}
```

<span class="caption">Listing 8-3: Common `gleam/result` functions</span>

<details class="predict">
<summary>Predict: what list does <code>helpers()</code> return?</summary>

<span class="answer-label">Answer:</span>
`["Ok(40)", "Error(\"nope\")", "Error(\"NOPE\")", "0", "True"]`.
`result.map` changes the value inside an `Ok` and leaves an `Error` alone.
`result.map_error` does the reverse. `result.unwrap` gives the value or a
default. `result.is_ok` asks which variant it is.

</details>

The most important helper is `result.try`. It takes a `Result` and a
function to run on the success value, *where that function itself returns a
Result*. If the first result is an `Error`, it stops and returns that error.
Here's the same validation written two ways:

```gleam
{{#include ../../listings/ch08/errors/src/results.gleam:nested}}
```

<span class="caption">Listing 8-4: Validation with nested `case`</span>

```gleam
{{#include ../../listings/ch08/errors/src/results.gleam:chained}}
```

<span class="caption">Listing 8-5: The same validation as a pipeline</span>

`result.replace_error` swaps the useless `Nil` for a real error, then
`result.try` runs the age check only if parsing worked. Errors flow past the
remaining steps untouched. (This is sometimes called "railway-oriented
programming": a success track and an error track, with each step able to
switch you from the first to the second.)

| Function | Does | Python equivalent |
|----------|------|-------------------|
| `result.map(r, f)` | transform the `Ok` value | `f(x)` inside a `try` |
| `result.map_error(r, f)` | transform the `Error` value | `except E as e: raise Other(e)` |
| `result.try(r, f)` | chain a step that can also fail | the next line inside a `try` |
| `result.replace_error(r, e)` | give a better error | `except ValueError: raise MyError` |
| `result.unwrap(r, default)` | value or default | `except: x = default` |
| `result.lazy_or(r, f)` | try an alternative if it failed | a second `try` in the `except` |
| `result.all(list)` | `Ok` of all values, or the first `Error` | |

## Lists of Results

Three ways to handle a list of things that might each fail:

```gleam
{{#include ../../listings/ch08/errors/src/results.gleam:lists}}
```

<span class="caption">Listing 8-6: All-or-nothing, best-effort, and split</span>

- **All or nothing**: `list.try_map` stops at the first error. Use it when
  one bad input makes the whole batch invalid.
- **Best effort**: `list.filter_map` keeps the successes and silently drops
  the failures.
- **Split**: `result.partition` gives you both, so you can process the good
  ones and report the bad ones. (It returns each list in reverse order,
  which doesn't matter if you only count them.)

## `Option`

`Option` is the other "might not be there" type:

```gleam
pub type Option(a) {
  Some(a)
  None
}
```

Use it when a value is legitimately **optional**, and absence isn't a
failure: a user's nickname, a middle name, a configuration override.

```gleam
{{#include ../../listings/ch08/errors/src/results.gleam:option}}
```

<span class="caption">Listing 8-7: An optional field</span>

**Rule of thumb:** a function's *return value* that might be missing because
something didn't work is a `Result` (even `Result(a, Nil)`; that's why
`list.first` and `dict.get` return Results). A *field* or *argument* that's
optional by design is an `Option`. The `gleam/option` module has the same
helpers as `result`, plus `option.to_result` and `option.from_result` to
convert between the two.
