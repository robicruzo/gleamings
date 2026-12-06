# Chapter 0: The Small Stuff

Every language has a layer of basics you need before you can do anything
interesting: what numbers look like, how to glue strings together, how to
write a function. You already know these concepts from Python, so this
chapter moves fast. It's a reference you can skim now and come back to,
not a lesson to memorise.

Here is a complete Gleam program that uses most of what this chapter covers.
You don't need to run it yet (Chapter 1 sets up your tools), but read it and
see how much you can guess.

<span class="filename">Filename: src/small_stuff.gleam</span>

```gleam
{{#include ../../listings/ch00/small_stuff/src/small_stuff.gleam:all}}
```

<span class="caption">Listing 0-2: A small program that averages some scores</span>

It prints:

```text
{{#include ../../listings/ch00/small_stuff/output.txt}}
```

A few things are already visible:

- `import gleam/int` brings in a **module**. Functions are called through
  it: `int.sum`, `int.to_string`. Gleam has no methods. You don't write
  `scores.sum()`, you write `int.sum(scores)`.
- `let` gives a name to a value. There is no `var`, and nothing is ever
  reassigned.
- Ints and floats are different types with **different operators**: `/.`
  divides floats and `>.` compares them.
- Strings are joined with `<>`, not `+`.
- `case` is how you make decisions. There is no `if`.
- The last expression in a function is its return value. There is no
  `return` keyword.
- `pub fn` is public (other modules can use it); `fn` is private.

The three sections of this chapter go through each of these in turn.

- [Numbers, Strings, and Booleans](ch00-01-scalars.md)
- [Lists, Tuples, and Friends](ch00-02-collections.md)
- [Functions, `case`, and the Pipe](ch00-03-functions-case-pipe.md)

<div class="box">

**Coming from Python.** If you take one thing from this chapter, take this:
*Gleam has no statements, only expressions.* `case`, blocks `{ ... }`, and
function bodies all produce values. Where Python would write

```python
if score > 75:
    label = "pass"
else:
    label = "fail"
```

Gleam writes

```gleam
let label = case score > 75 {
  True -> "pass"
  False -> "fail"
}
```

</div>
