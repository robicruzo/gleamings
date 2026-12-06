# Numbers, Strings, and Booleans

## Ints

```gleam
let a = 42
let b = -7
let million = 1_000_000   // underscores are allowed anywhere, for readability
let hex = 0xff            // 255
let binary = 0b1010       // 10
```

The arithmetic operators are the ones you expect: `+ - * / %`. Two of them
behave differently from Python:

```gleam
7 / 2    // 3    integer division, like Python's //
-7 / 2   // -3   truncates toward zero (Python's // gives -4)
-7 % 3   // -1   remainder takes the sign of the left side (Python gives 2)
1 / 0    // 0    !!
```

Yes: **dividing by zero gives zero.** Gleam has no exceptions, so `/`
can't "raise" anything, and the language designers chose a total
definition over a crash. When a zero divisor would be a bug in *your*
program, use `int.divide`, which returns a value that forces you to deal with
the problem:

```gleam
int.divide(10, 2)  // Ok(5)
int.divide(1, 0)   // Error(Nil)
```

`Ok` and `Error` are the `Result` type, which you'll meet properly in
Chapter 8. For now, read `Error(Nil)` as "this failed, and there is
nothing more to say about why."

On the BEAM, Ints have **arbitrary precision**, like Python's:

```gleam
1_000_000_000_000 * 1_000_000_000_000
// 1_000_000_000_000_000_000_000_000, no overflow
```

(When Gleam compiles to JavaScript, Ints are JavaScript numbers and lose
precision past 2⁵³. This book targets the BEAM throughout.)

Comparisons on Ints use `<`, `<=`, `>`, `>=`. Equality is `==` and `!=`,
and works on *any* type.

## Floats

```gleam
let pi = 3.14159
let tiny = 1.0e-9
```

Floats get their own operators, each with a trailing dot:

| Ints | Floats |
|------|--------|
| `+ - * /` | `+. -. *. /.` |
| `< <= > >=` | `<. <=. >. >=.` |

This looks fussy for about a day. The reason for it is that Gleam **never
converts between types for you**. In Python, `1 + 2.5` silently turns `1`
into a float. In Gleam that's a type error, and it means that whenever you
see `a + b`, you know without looking anything up that both are Ints and the
result is an Int. To mix them, convert explicitly:

```gleam
int.to_float(3) +. 2.5    // 5.5
float.round(2.5)          // 3
float.truncate(2.9)       // 2
float.floor(2.9)          // 2.0 (still a Float)
```

Floats are IEEE 754 doubles, with the same rounding surprises as everywhere
else (`0.1 +. 0.2 == 0.30000000000000004`), and `1.0 /. 0.0` is `0.0` for
the same reason as before. `float.divide` returns a `Result` if you want to
catch it.

## Strings

```gleam
let name = "Lucy"
let greeting = "Hello, " <> name <> "!"   // "Hello, Lucy!"
let multi = "Strings can
span lines"
let escaped = "Tab:\t quote:\" newline:\n unicode:\u{1F600}"
```

Strings are UTF-8, and always written with double quotes. There's no string
interpolation (no f-strings), so you build strings with `<>` and convert
other values with `int.to_string`, `float.to_string`, or, for anything at
all, `string.inspect`:

```gleam
"Score: " <> int.to_string(42)   // "Score: 42"
string.inspect([1, 2])           // "[1, 2]"
string.inspect("hi")             // "\"hi\"" (quoted, like Python's repr)
```

The `gleam/string` module has what you'd expect: `string.length`,
`string.uppercase`, `string.trim`, `string.split`, `string.replace`,
`string.contains`, `string.starts_with`, and so on. `string.length`
counts **graphemes**, the characters a human would count:

```gleam
string.length("naïve")   // 5
string.length("👩‍👩‍👧")  // 1, even though it is several code points
```

Going the other way, from text to a number, can fail, so it returns a
`Result`:

```gleam
int.parse("42")          // Ok(42)
int.parse("forty-two")   // Error(Nil)
```

## Booleans and `Nil`

```gleam
True && False   // False
True || False   // True
!True           // False
```

`True` and `False` are capitalised because they're ordinary values of a type
called `Bool`, just as `Ok` and `Error` are values of the type `Result`.
`&&` and `||` short-circuit, as in Python.

`Nil` is the "nothing interesting here" value. A function that only prints
something returns `Nil`, like a Python function with no `return` returns
`None`. Unlike `None`, **`Nil` can't sneak into places it doesn't belong**.
A function that says it returns a `String` always returns a string, never
`Nil`. You'll see how Gleam represents "maybe there's no value" in Chapter 8.

## Equality is structural

`==` compares values by their contents, on any type:

```gleam
[1, 2, 3] == [1, 2, 3]   // True
#(1, "a") == #(1, "a")   // True
"abc" != "abd"           // True
```

There is no `is` vs `==` distinction, because there's no identity to compare:
values never change, so two equal values are interchangeable.

But **both sides must have the same type**. This doesn't compile:

```gleam,does_not_compile
1 == 1.0
```

The compiler tells you it expected an `Int` on the right and got a
`Float`. Comparing strings with `<` doesn't compile either. Use
`string.compare` (Chapter 7 explains the `Order` type it returns).

<details class="predict">
<summary>Predict: what do these evaluate to?</summary>

```gleam
10 / 4
10.0 /. 4.0
-10 / 4
10 % 0
string.length("hello" <> " " <> "world")
```

<span class="answer-label">Answer:</span> `2`, `2.5`, `-2` (truncated toward
zero), `0` (division and remainder by zero give zero), and `11`.

</details>
