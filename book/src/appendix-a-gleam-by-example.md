# Appendix A: Gleam by Example

A one-page tour of the language, for looking things up. Each snippet is
taken from `listings/appendix/by_example`, where a test checks the values
shown in the comments.

## Values

```gleam
{{#include ../../listings/appendix/by_example/src/by_example.gleam:values}}
```

Types: `Int`, `Float`, `String`, `Bool`, `Nil`. No implicit conversions.

## Arithmetic

```gleam
{{#include ../../listings/appendix/by_example/src/by_example.gleam:arithmetic}}
```

`["13", "3", "1", "3.5", "10.5"]`. Ints use `+ - * / %`; Floats use
`+. -. *. /.`. Integer division truncates, and dividing by zero returns 0.

## Strings

```gleam
{{#include ../../listings/appendix/by_example/src/by_example.gleam:strings}}
```

`<>` concatenates. `string.inspect` shows any value as Gleam syntax.

## Functions, captures, and pipes

```gleam
{{#include ../../listings/appendix/by_example/src/by_example.gleam:functions}}
```

`[8, 15, 6]`. `add(10, _)` is a capture; `a |> f(b)` means `f(a, b)`.

## Labelled arguments

```gleam
{{#include ../../listings/appendix/by_example/src/by_example.gleam:labels}}
```

`["Hi, Bo", "Hello, Ada"]`. Labels can be given in any order; `name:` is
shorthand for `name: name`.

## `case`, guards, and alternatives

```gleam
{{#include ../../listings/appendix/by_example/src/by_example.gleam:case}}
```

## Custom types

```gleam
{{#include ../../listings/appendix/by_example/src/by_example.gleam:custom_types}}
```

## Records and record update

```gleam
{{#include ../../listings/appendix/by_example/src/by_example.gleam:records}}
```

`#("Ada", User("Ada", 37))`.

## Lists and recursion

```gleam
{{#include ../../listings/appendix/by_example/src/by_example.gleam:lists}}
```

`lists()` is `[20, 40, 60]`; `sum([1, 2, 3])` is `6`.

## Tuples

```gleam
{{#include ../../listings/appendix/by_example/src/by_example.gleam:tuples}}
```

`6`.

## Dicts

```gleam
{{#include ../../listings/appendix/by_example/src/by_example.gleam:dicts}}
```

`Ok(5)`.

## Results and `use`

```gleam
{{#include ../../listings/appendix/by_example/src/by_example.gleam:results}}
```

`"5"` gives `Ok(5)`, `"-5"` gives `Error("not positive")`, and `"five"`
gives `Error("not a number")`.

## Options

```gleam
{{#include ../../listings/appendix/by_example/src/by_example.gleam:options}}
```

## Folding

```gleam
{{#include ../../listings/appendix/by_example/src/by_example.gleam:fold}}
```

`#(6, "AB")`.

## Constants

```gleam
{{#include ../../listings/appendix/by_example/src/by_example.gleam:constants}}
```

## Processes and actors (Chapters 13–14)

```gleam
import gleam/erlang/process
import gleam/otp/actor

// Send and receive
let inbox = process.new_subject()
process.spawn(fn() { process.send(inbox, "hi") })
let assert Ok("hi") = process.receive(inbox, within: 1000)

// An actor
let assert Ok(started) =
  actor.new(0)
  |> actor.on_message(fn(count, message) {
    case message {
      Increment -> actor.continue(count + 1)
      Get(reply_to) -> {
        process.send(reply_to, count)
        actor.continue(count)
      }
    }
  })
  |> actor.start
actor.send(started.data, Increment)
let count = actor.call(started.data, waiting: 1000, sending: Get)
```

## Keywords

| Keyword | Meaning | Chapter |
|---------|---------|---------|
| `let` | bind a name to a value | 3 |
| `let assert` | bind with a pattern that might not match (crashes if it doesn't) | 8 |
| `assert` | crash unless the expression is `True` (mostly in tests) | 1, 10 |
| `case` | branch on patterns | 5 |
| `fn` | define a function | 4 |
| `pub` | make public | 9 |
| `type` | define a custom type | 5 |
| `opaque` | hide a type's constructors outside its module | 9 |
| `const` | module-level constant | 3 |
| `import` | use another module | 9 |
| `use` | turn the rest of the block into a callback | 8 |
| `todo` | not implemented yet (crashes, with a warning) | 1, 8 |
| `panic` | crash unconditionally | 8 |
| `echo` | print a value with its location, and return it | 0 |
| `as` | rename an import, name a pattern, or add a message to `todo`/`panic`/`let assert` | 5, 8, 9 |
