# The Compiler Is Your Pair Programmer

In Python you find most mistakes by running the program and watching it
crash, ideally in a test and not in production. In Gleam you find most of
them before the program runs at all, and the compiler explains them in
plain English. Learning to *read* those messages, instead of glancing at
them and guessing, is the most valuable skill in this chapter.

Here are three mistakes everyone makes in their first hour.

## Mixing types

```gleam,does_not_compile
{{#include ../../listings/ch01/broken/type_mismatch/src/hello_beam.gleam}}
```

```text
{{#include ../../listings/ch01/broken/type_mismatch/output.txt}}
```

Every error has the same shape:

1. a **title** (`Type mismatch`);
2. the **location**: file, line, and column;
3. the offending code, **underlined**;
4. an **explanation**, often with what was expected and what was found.

Here the fix is to convert explicitly: `int.to_string(count)`. Python would
have raised a `TypeError` at runtime. JavaScript would have quietly printed
"You have 3 new messages" and then, someday, "You have undefined new
messages". Gleam refuses to compile it.

## Typos

```gleam,does_not_compile
{{#include ../../listings/ch01/broken/typo/src/hello_beam.gleam}}
```

```text
{{#include ../../listings/ch01/broken/typo/output.txt}}
```

The compiler knows every function in every module, so typos are caught
immediately, often with a suggestion. Python would only notice when that
line actually ran.

## Forgetting a case

This is the big one.

```gleam,does_not_compile
{{#include ../../listings/ch01/broken/inexhaustive/src/hello_beam.gleam}}
```

```text
{{#include ../../listings/ch01/broken/inexhaustive/output.txt}}
```

`answer` is a `Result`, which is either `Ok(something)` or
`Error(something)`. We handled the `Ok`s and forgot the `Error`. The compiler
noticed, and it tells us exactly which pattern is missing.

This check is called **exhaustiveness checking**, and it changes how you
program. In Python, when you add a new kind of thing (a new status, a new
message type, a new shape), you have to hunt down every `if/elif` chain that
should handle it. In Gleam you add the new variant and the compiler hands you
a list of every place that needs updating. Chapter 5 builds on this
heavily.

## Let the compiler drive

Experienced Gleam programmers don't treat errors as failures. They use the
compiler as a to-do list. Two features make that easy.

**`todo`** marks code you haven't written yet. It compiles (with a warning)
and crashes if it runs:

```gleam
pub fn parse_config(text: String) -> Config {
  todo as "parse the config file"
}
```

This lets you sketch the shape of a program, get everything type-checking,
and fill in the pieces one at a time. Every exercise in this book starts as
a `todo`.

**Code actions** in your editor write code for you. Put your cursor on an
incomplete `case` and ask for code actions (Ctrl+. or Cmd+. in VS Code):
"Add missing patterns" fills in every missing branch. Other actions add
type annotations, add missing imports, fill in labels, extract variables,
convert between pipes and nested calls, and even generate a JSON decoder
from a type. The
[language server reference](https://gleam.run/documentation/language-server-reference)
lists them all.

The loop looks like this:

1. Write the types and function signatures you think you need.
2. Write `todo` in the bodies.
3. Compile. Fix what the compiler complains about.
4. Replace one `todo` with real code. Compile again.
5. Repeat until no `todo`s are left and the tests pass.

You'll follow exactly this loop in the next chapter.

## Exercises

Do the Chapter 0 exercises now if you haven't yet:

```console
$ ./gleamings 0
```

While you work, make at least one of each mistake above **on purpose**:
use `+` on two Floats, misspell a function, remove a `case` branch. Read
each error message all the way through. Seeing an error for the first time
when you caused it on purpose is much less stressful than seeing it when you
didn't.

## Rate yourself

<div class="skill-check" data-skill="basics"></div>

## Review

These questions are about [Chapter 0](ch00-00-the-small-stuff.md). Answer
them from memory before you check.

<details class="predict">
<summary>Why does Gleam have separate operators for Int and Float arithmetic?</summary>

Because Gleam never converts between types implicitly. Separate operators
mean `a + b` always tells you, without looking anything up, that both sides
are Ints and the result is an Int.

</details>

<details class="predict">
<summary>What does <code>[0, ..xs]</code> do to <code>xs</code>?</summary>

Nothing. It builds a new list whose first element is `0` and whose tail *is*
`xs`, shared, not copied. `xs` is unchanged, as every value always is.

</details>
