# Appendix C: Reading Compiler Errors

Gleam's error messages are among the best of any language, but they still
take practice to read quickly. Every message has the same parts:

```text
error: <what kind of problem>
  ┌─ <file>:<line>:<column>
  │
N │ <the offending line>
  │       ^^^^ <a short note, often a suggestion>

<a longer explanation: usually "expected this, found that">

Hint: <sometimes, a concrete fix>
```

Read them in this order: **title** (what kind of mistake), **underline**
(exactly where), **expected/found** (the mismatch), **hint** (the fix). And
read the *first* error first. Later errors are often consequences of it.

Here are the errors you'll meet most, all captured from the real compiler.

## Using Int operators on Floats

```gleam,does_not_compile
{{#include ../../listings/appendix/broken/float_plus/src/errors.gleam}}
```

```text
{{#include ../../listings/appendix/broken/float_plus/output.txt}}
```

Two errors from one mistake. `+` is Int-only, so the compiler concludes
`a + b` is an Int, which then clashes with `/.`. The second message ("Use
`+.` instead") is the real fix.

## Mixing Strings and Ints

You saw this in Chapter 1: `"You have " <> count` where `count` is an Int.
Convert with `int.to_string`.

## Forgetting an import

```gleam,does_not_compile
{{#include ../../listings/appendix/broken/missing_import/src/errors.gleam}}
```

```text
{{#include ../../listings/appendix/broken/missing_import/output.txt}}
```

Every module, even the standard library's, needs an `import`. Your editor's
code actions can add it for you.

## Wrong number of arguments

```gleam,does_not_compile
{{#include ../../listings/appendix/broken/wrong_arity/src/errors.gleam}}
```

```text
{{#include ../../listings/appendix/broken/wrong_arity/output.txt}}
```

There's no currying (Chapter 4). `string.append` needs both its arguments.
You probably meant to pipe: `string.uppercase(text) |> string.append("!")`.

## A field that doesn't exist

```gleam,does_not_compile
{{#include ../../listings/appendix/broken/unknown_field/src/errors.gleam}}
```

```text
{{#include ../../listings/appendix/broken/unknown_field/output.txt}}
```

The error lists the fields that *do* exist. On a type with several variants,
only fields shared by every variant are accessible without matching first
(Chapter 5).

## Returning the wrong thing

```gleam,does_not_compile
{{#include ../../listings/appendix/broken/unused_result_value/src/errors.gleam}}
```

```text
{{#include ../../listings/appendix/broken/unused_result_value/output.txt}}
```

The last expression of a function is its return value. `main` promises
`Nil`, but its last expression is an `Int`. Either use the value (print it)
or discard it explicitly: `let _ = total(prices)`.

## A `case` that misses something

```text
error: Inexhaustive patterns
...
The missing patterns are:

    Error(_)
```

Add the missing branches. Your editor's "Add missing patterns" action writes
them for you. See Chapter 1 and Chapter 5.

## A `let` pattern that might not match

```text
error: Inexhaustive pattern
...
This assignment uses a pattern that does not match all possible values.
```

A plain `let` must always match. Use a `case`, or `let assert` if a
mismatch would be a bug (Chapter 8).

## A `Result` used as if it were the value

```text
The * operator expects arguments of this type:
    Int
But this argument has this type:
    Result(Int, Nil)
```

Unwrap it first, with `case`, `result.try`, `result.unwrap`, or `let assert`.
See Chapter 8.

## Error types that don't line up

```text
Expected type:
    Result(Int, SignupError)
Found type:
    Result(Int, Nil)
```

Every step in a `result.try` chain needs the same error type. Convert with
`result.replace_error` or `result.map_error` (Chapter 8).

## Using something private

```text
error: Use of private value
`toolkit/email` does define `Email`, but it is private and cannot be
accessed by other modules.
```

Either the item needs `pub`, or (if it's an opaque type's constructor) the
module's author wants you to use a smart constructor instead (Chapter 9).

## Common warnings

Warnings don't stop compilation, but read them anyway:

| Warning | Usually means |
|---------|---------------|
| Unused variable / argument | a typo, or a value you forgot to use; prefix with `_` if it's deliberate |
| Unused imported module | delete the import |
| Todo found | there's a `todo` left; the code will crash if it reaches it |
| Redundant comparison | the compiler can see the result is always the same |
| Detached doc comment | a `///` comment that isn't attached to a definition; use `//` |
