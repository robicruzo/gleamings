# `use`: Flattening the Pyramid

## The problem

Here's a signup function. It needs to validate a name, an age, and an email,
in that order, stopping at the first problem. Each validator returns a
`Result`. With `result.try`, it looks like this:

<span class="filename">Filename: src/signup.gleam</span>

```gleam
{{#include ../../listings/ch08/errors/src/signup.gleam:pyramid}}
```

<span class="caption">Listing 8-8: The pyramid of doom</span>

It's correct, and it's horrible. Every step indents further, and the actual
point of the function (build a `User`) is buried at the bottom right. With
ten steps, you'd fall off the screen.

## The fix

```gleam
{{#include ../../listings/ch08/errors/src/signup.gleam:use}}
```

<span class="caption">Listing 8-9: The same function with `use`</span>

This compiles to *exactly the same code* as Listing 8-8. `use` is pure
syntax sugar, and here's the whole rule:

> `use x <- f(args)` followed by more code means
> `f(args, fn(x) { more code })`.

Everything after the `use` line, to the end of the block, becomes an
anonymous function, and that function is passed as the **last argument**
to `f`. Look at `use name <- result.try(parse_name(name))`:

- `f` is `result.try`;
- its first argument is `parse_name(name)`;
- the rest of the function becomes `fn(name) { ... }`, the second argument.

So `result.try` gets to decide whether the rest of the function runs at all.
If `parse_name` returned an `Error`, `result.try` returns that error and
never calls the callback, which gives you early return without a `return`
keyword.

<div class="box">

**Coming from other languages.** If you know Rust, `use x <- result.try(e)`
plays the role of `let x = e?;`. If you know JavaScript, it's like `await`,
but not hard-wired to one type. It's closest to Haskell's `do` notation,
minus the type classes. And unlike all of those, it's not special to
errors at all.

</div>

## `use` works with any callback-taking function

Because `use` is just "turn the rest into a callback", it works with *any*
function whose last argument is a function:

<span class="filename">Filename: src/use_demo.gleam</span>

```gleam
{{#include ../../listings/ch08/errors/src/use_demo.gleam:use_general}}
```

<span class="caption">Listing 8-10: `use` with no bound variable</span>

`with_logging` takes a zero-argument callback, so the `use` line binds
nothing: `use <- with_logging("sum")`. The two functions are identical. You'll
see this shape all over web code in Chapter 17: `use <- wisp.log_request(req)`
wraps the rest of a request handler with logging.

It even works with lists:

```gleam
{{#include ../../listings/ch08/errors/src/use_demo.gleam:use_list}}
```

<span class="caption">Listing 8-11: Nested loops with `use` and `list.flat_map`</span>

<details class="predict">
<summary>Predict: what does <code>pairs()</code> return?</summary>

<span class="answer-label">Answer:</span>
`[#(1, "a"), #(1, "b"), #(2, "a"), #(2, "b")]`. Desugared, it's
`list.flat_map([1, 2], fn(number) { list.map(["a", "b"], fn(letter) { #(number, letter) }) })`.
That's a Python list comprehension `[(n, l) for n in [1, 2] for l in "ab"]`.

</details>

## Guards: early return for conditions

`bool.guard` returns early when a condition holds, and runs the rest
otherwise:

```gleam
{{#include ../../listings/ch08/errors/src/use_demo.gleam:guard}}
```

<span class="caption">Listing 8-12: Guard clauses with `bool.guard`</span>

This is the Gleam version of Python's "guard clause" style
(`if amount <= 0: return ...` at the top of a function).

## A type error you'll meet

`result.try` doesn't change the error type. Every step in a chain must share
one. Forget to convert a step's error, and the compiler objects:

```gleam,does_not_compile
{{#include ../../listings/ch08/broken/wrong_error_type/src/errors.gleam}}
```

```text
{{#include ../../listings/ch08/broken/wrong_error_type/output.txt}}
```

`int.parse` fails with `Nil`, but the function promises `SignupError`. The
fix is to convert first:
`int.parse(text) |> result.replace_error(InvalidAge(text))`. When you see a
`Result(x, Nil)` vs `Result(x, YourError)` mismatch, reach for
`replace_error` or `map_error`.

## Collecting every error

`result.try` stops at the *first* error. For a signup form you might want
*all* of them at once, so the user can fix everything in one go:

```gleam
{{#include ../../listings/ch08/errors/src/signup.gleam:all_errors}}
```

<span class="caption">Listing 8-13: Validating everything and collecting every error</span>

Here we run all three validators unconditionally, then match on all three
results at once. If they're all `Ok`, build the user; otherwise keep just the
errors. Different needs, different shape. Both are just functions over
values, with no special exception machinery.
