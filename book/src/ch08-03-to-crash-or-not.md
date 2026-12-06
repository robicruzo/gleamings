# To Crash or Not to Crash

Gleam has no exceptions, but it can crash. Three keywords do it:

- `panic` crashes unconditionally, with an optional message:
  `panic as "unreachable"`;
- `todo` crashes with a "not implemented" message (and a compiler warning,
  so you don't ship it);
- `let assert` crashes if its pattern doesn't match.

```gleam
{{#include ../../listings/ch08/errors/src/crash.gleam:let_assert}}
```

<span class="caption">Listing 8-14: `let assert` with a message</span>

If you've followed the chapter so far, this might seem contradictory: why
would a language built around errors-as-values let you crash at all?

## Two kinds of failure

There are two very different kinds of thing that go wrong:

1. **Expected failures**: things that happen in the normal course of
   events. The user typed "abc" into the age field. The file doesn't exist.
   The network timed out. The username is taken. Your program should handle
   these, so they're **values**: `Result`s that callers deal with.
2. **Bugs and broken invariants**: things that "can't happen" if the
   program is correct. A constant you wrote yourself fails to parse. A list
   you just checked is non-empty turns out to be empty. There is no sensible
   way to "handle" these. Something is wrong with the code, and the honest
   response is to **stop**.

`Result` is for the first kind. `let assert`, `panic`, and `todo` are for
the second. In `port()` above, if `default_port` doesn't parse, that's a typo
in our own source code. Returning `Result(Int, Nil)` would force every caller
to handle an error that can only happen if the program is broken. Crashing,
with a message that explains which assumption failed, is more honest and
more useful.

## A crash is not the end of the world, on the BEAM

In most languages, "crash" means the whole program dies. On the BEAM, a
crash takes down only the **process** it happened in, and processes are
tiny and cheap (Chapter 13). Erlang systems are built from many processes
watched by **supervisors** that restart them when they crash (Chapter 15).

That leads to the BEAM's famous philosophy, **"let it crash"**:

- handle the errors you *expect* and can do something about, as values;
- don't write defensive code for situations you can't meaningfully recover
  from; let the process crash, and let a supervisor restart it in a known
  good state.

A web server built this way doesn't need a `try/except` around every
request: if one request's process crashes on bad data, that request fails,
the error is logged, and every other request carries on. You'll build
exactly that in Chapter 17.

## A decision guide

| Situation | Use |
|-----------|-----|
| Bad user input, missing file, network error, "not found" | `Result` with a descriptive error type |
| A value that's optional by design | `Option` |
| Something that's only false if *your code* has a bug | `let assert ... as "why this can't fail"` |
| Code you haven't written yet | `todo as "what's missing"` |
| A branch the type system can't rule out but logic can | `panic as "why this can't happen"` |
| Startup configuration that must be valid for the app to run at all | `let assert`: crash early and loudly |
| Tests | `let assert` freely: a crash *is* a test failure |

Always add `as "..."` to a `let assert` or `panic` in application code. The
message is shown in the crash report, and "default_port must be a valid
integer" is far easier to debug than a bare pattern-match failure.

## Summary

- Failure is a value: `Result(value, error)` in return types, `Option(a)` for
  optional data.
- Give errors custom types with one variant per failure; turn them into text
  at the edges.
- `result.map`, `try`, `map_error`, `replace_error`, `unwrap`, and
  `list.try_map`/`filter_map` cover most needs.
- `use x <- f(a)` means `f(a, fn(x) { rest })`. With `result.try` it gives
  you early return; it works with any callback-last function.
- Every step in a `result.try` chain shares one error type; convert with
  `replace_error`/`map_error`.
- Crash (`let assert`, `panic`) only for bugs and broken invariants. On the
  BEAM, crashes are contained and supervised.

## Exercises

```console
$ ./gleamings 8
```

Nine exercises: a forgiving number parser (watch out, `float.parse("3")` is
an error!), a safe average, a point parser built with `use`, a three-step
lookup with a custom error type, password validation with `bool.guard`,
all-or-nothing and best-effort list parsing, and two `Option` exercises.

## Rate yourself

<div class="skill-check" data-skill="errors"></div>

## Review

<details class="predict">
<summary>From Chapter 7: how do you sort by one key descending, then another ascending?</summary>

Compare the first key with the arguments swapped (`compare(b.x, a.x)`), then
pipe into `order.break_tie(compare(a.y, b.y))`.

</details>

<details class="predict">
<summary>From Chapter 7: why should you sort the output of <code>dict.to_list</code> before testing or displaying it?</summary>

Dicts are unordered. The order of `dict.to_list` is unspecified and can
differ between runs or versions.

</details>

<details class="predict">
<summary>From Chapter 4: what does <code>int.add</code> (without parentheses) refer to, and what's its type?</summary>

The function itself, as a value: `fn(Int, Int) -> Int`. You can pass it to
`list.fold` or `zip_with` directly.

</details>
