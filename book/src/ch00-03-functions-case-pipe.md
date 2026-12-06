# Functions, `case`, and the Pipe

## Functions

```gleam
pub fn area(width: Int, height: Int) -> Int {
  width * height
}
```

The body is a sequence of expressions, and **the value of the last one is the
return value**. There's no `return` keyword, and so no early return either.
That sounds limiting, and Chapter 8 shows why you won't miss it.

The type annotations on arguments and the return type are optional. The
compiler infers them either way, but by convention you write them on every
top-level function, because they're excellent documentation.

You call a function the way you'd expect: `area(3, 4)`. Functions from
another module go through the module name: `int.to_string(12)`.

Functions are values too. You can write one inline with `fn` and pass it to
another function:

```gleam
list.map([1, 2, 3], fn(x) { x * 2 })   // [2, 4, 6]
```

Python's `lambda x: x * 2` is the same idea, except that a Gleam anonymous
function can contain as many lines as you like.

## `case`

`case` is Gleam's only way to branch. It compares a value against
**patterns**, top to bottom, and evaluates the first branch that matches:

```gleam
pub fn describe(count: Int) -> String {
  case count {
    0 -> "none"
    1 -> "one"
    _ -> "many"
  }
}
```

`_` matches anything. The compiler checks that your patterns cover
**every possible value**. Forget the `_` branch here and you get a compile
error listing the values you missed. That check is one of the best features
in the language, and Chapter 5 is mostly about it.

Because there's no `if`, a yes/no decision is a `case` on a `Bool`:

```gleam
case temperature > 30 {
  True -> "hot"
  False -> "fine"
}
```

`case` can also take a tuple apart, look inside lists, match on the start of a
string, and much more. That's all Chapter 5.

## Blocks

Curly braces group expressions into a single expression whose value is the
last one inside. Use them to override precedence (Gleam uses braces, not
parentheses, for grouping arithmetic) or to build a value in a few steps:

```gleam
let average = { a +. b } /. 2.0

let message = {
  let first = "Hello"
  let second = "world"
  first <> ", " <> second
}
```

## The pipe: `|>`

This is where people with a Tidyverse background smile. `a |> f(b)` means
`f(a, b)`: the value on the left becomes the **first argument** of the call
on the right.

```gleam
"  Gleam  "
|> string.trim
|> string.lowercase
|> string.append(" rocks")
// "gleam rocks"
```

Without the pipe you'd write that inside out:

```gleam
string.append(string.lowercase(string.trim("  Gleam  ")), " rocks")
```

It's exactly R's `|>` (and `%>%`): you read the data flowing top to bottom
instead of decoding nested calls from the inside out. Gleam's standard
library is designed around it. The "main" argument (the list, the string,
the dict) is almost always first, so nearly everything pipes.

## Printing and debugging

`io.println` prints a string followed by a newline. To print *any* value
while debugging, use the `echo` keyword. It prints the value with the file
and line number, then returns the value unchanged, so you can drop it into
the middle of a pipeline:

```gleam
[1, 2, 3]
|> list.map(fn(x) { x * x })
|> echo
|> int.sum
```

prints

```text
src/scratch.gleam:9
[1, 4, 9]
```

and the pipeline carries on as if `echo` weren't there. `echo` is for
debugging only: remove it when you're done (searching for `echo ` finds them
all).

## Comments

```gleam
// An ordinary comment.

/// A documentation comment, attached to the function below it.
/// `gleam docs build` turns these into HTML documentation.
pub fn documented() -> Nil {
  Nil
}

//// A module comment, at the top of a file, describing the whole module.
```

## You're ready

That's enough to read most Gleam code. If something in a later chapter looks
unfamiliar, come back here. The [Gleam by Example](appendix-a-gleam-by-example.md)
appendix is the same material condensed into a cheat sheet.

## Exercises

The exercises for this chapter are in `exercises/src/ch00_small_stuff.gleam`.
Once you've set up Gleam in Chapter 1, run:

```console
$ ./gleamings 0
```

You'll see ten exercises, all failing with "not written yet". Open the file,
replace each `todo` with an implementation, and run the command again. The
tests that check your work are in `exercises/test/ch00_small_stuff_test.gleam`:
read them when an exercise is unclear, because they're the precise spec.

<details class="predict">
<summary>Predict: what does this function return for <code>-3</code>, <code>0</code>, and <code>8</code>?</summary>

```gleam
fn sign(n: Int) -> String {
  case n > 0 {
    True -> "positive"
    False ->
      case n == 0 {
        True -> "zero"
        False -> "negative"
      }
  }
}
```

<span class="answer-label">Answer:</span> `"negative"`, `"zero"`, `"positive"`.
Nested `case`s like this work but quickly get hard to read. Chapter 5 shows
**guards**, which flatten it to three lines.

</details>
