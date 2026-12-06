# Functions Are Values

In Chapter 3 you saw that Gleam has no mutable variables. This chapter is
the other half of the story: since you can't *change* data, programs are
built by *transforming* it, and the tool for transforming data is the
function. Functional programming is called that for a reason.

The central idea: **a function is a value**, like an Int or a String. You can
give it a name, put it in a list, pass it to another function, and return it
from a function. Once that sinks in, a huge amount of repetitive code turns
into small reusable pieces.

## Named functions and labelled arguments

You've seen named functions already:

```gleam
pub fn area(width: Int, height: Int) -> Int {
  width * height
}
```

When a function takes several arguments of the same type, call sites get
hard to read. Is it `transfer(100, "checking", "savings")` or
`transfer(100, "savings", "checking")`? Python solves this with keyword
arguments. Gleam has **labelled arguments**:

```gleam
{{#include ../../listings/ch04/functions/src/functions.gleam:labelled}}
```

<span class="caption">Listing 4-1: Labelled arguments</span>

Each argument has two names: the **label** used by callers (`from`) and the
**name** used inside the function (`source`). Often they're the same
(`amount amount`), and they differ when the best word for the caller isn't a
good variable name. `from` reads beautifully at the call site, but inside
the function `source` is clearer.

Labelled arguments can be passed in any order, and the labels are optional
(the third call in the list uses none). When the variable you're passing
already has the label's name, there's a shorthand:

```gleam
{{#include ../../listings/ch04/functions/src/functions.gleam:shorthand}}
```

<span class="caption">Listing 4-2: Label shorthand: `amount:` means `amount: amount`</span>

Gleam has **no default arguments** and **no variable-length argument
lists**. Every call passes every argument. It's a little more typing, and it
means you never have to wonder what value an argument quietly defaulted to.

## Anonymous functions

`fn(arguments) { body }` makes a function without a name:

```gleam
{{#include ../../listings/ch04/functions/src/functions.gleam:anonymous}}
```

<span class="caption">Listing 4-3: An anonymous function, bound to a name and passed to `list.map`</span>

`double` is an ordinary value whose type is `fn(Int) -> Int`: "a function
that takes an Int and returns an Int". `list.map` calls it on every element
and collects the results into a new list: `[2, 4, 6]`.

Unlike Python's `lambda`, an anonymous Gleam function can contain any number
of expressions, and it's just as powerful as a named one.

## Closures

An anonymous function can use names from the scope where it was created:

```gleam
{{#include ../../listings/ch04/functions/src/functions.gleam:closures}}
```

<span class="caption">Listing 4-4: `add_bonus` closes over `bonus`</span>

`add_bonus` "closes over" `bonus`, which is why it's called a **closure**.
Because `bonus` can never change (Chapter 3), the closure's behaviour is
fixed the moment it's created. Closures in Gleam never have the
"late-binding" surprises they have in Python loops.

## Higher-order functions

A function that takes or returns another function is called a
**higher-order function**. `list.map` is one. Writing your own is easy:

```gleam
{{#include ../../listings/ch04/functions/src/functions.gleam:higher_order}}
```

<span class="caption">Listing 4-5: Taking a function as an argument, and returning one</span>

<details class="predict">
<summary>Predict: what does <code>higher_order()</code> return?</summary>

<span class="answer-label">Answer:</span> `#(18, "hey!!", 100)`.
`apply_twice(triple, 2)` is `triple(triple(2))` = `triple(6)` = `18`. The
string version appends `"!"` twice. `make_multiplier(10)` applied twice to `1`
gives `100`.

</details>

Look at the type of `apply_twice`: `fn(a) -> a` and `x: a`. The lowercase `a`
is a **type variable**. It means "any type, as long as it's the same type
in every place `a` appears". So `apply_twice` works on Ints, Strings, lists,
anything, but `f` must take and return the same type as `x`. That's how one
function works for many types and is still fully type-checked. Chapter 9
covers these **generics** in depth.

`make_multiplier` *returns* a function. Its return type, `fn(Int) -> Int`,
is written exactly like any other type. Functions that build functions are a
common way to configure behaviour: `make_multiplier(3)` is a "tripler", made
on demand.

## Function captures

Writing `fn(x) { int.add(x, 1) }` gets old. Gleam has a shorthand called a
**function capture**: call a function with `_` in place of one argument, and
you get a new function that takes that argument.

```gleam
{{#include ../../listings/ch04/functions/src/functions.gleam:captures}}
```

<span class="caption">Listing 4-6: Function captures</span>

`int.add(_, 1)` means `fn(x) { int.add(x, 1) }`. The hole can be in any
position: `int.subtract(10, _)` is `fn(x) { 10 - x }`. Only one hole is
allowed:

```gleam,does_not_compile
{{#include ../../listings/ch04/broken/two_captures/src/functions.gleam}}
```

```text
{{#include ../../listings/ch04/broken/two_captures/output.txt}}
```

You don't need a capture at all here, by the way: `int.add` on its own is
already a function value of type `fn(Int, Int) -> Int`. A function name
without parentheses refers to the function itself.

<div class="box">

**No currying.** In Haskell or OCaml, `add 1` automatically returns a
function waiting for the second argument. Gleam doesn't do that: calling a
two-argument function with one argument is a compile error. Captures give you
the same convenience, explicitly.

</div>

## Pipes, properly

You met `|>` in Chapter 0. Here's the full rule: **`a |> f(b, c)` means
`f(a, b, c)`**. The left-hand value goes in as the *first* argument. And if
the call on the right has a capture hole, the value goes into the hole
instead:

```gleam
{{#include ../../listings/ch04/functions/src/functions.gleam:pipes}}
```

<span class="caption">Listing 4-7: Pipes, including piping into a capture</span>

In the second pipeline, `string.append("final_", _)` puts the piped value
*second*, giving `"final_report.csv"`. Use this when the data you're
piping isn't the function's first argument.

If you've written dplyr, this is all familiar:

| dplyr | Gleam |
|-------|-------|
| `df \|> filter(x > 3)` | `rows \|> list.filter(fn(r) { r.x > 3 })` |
| `df \|> mutate(y = x * 2)` | `rows \|> list.map(fn(r) { Row(..r, y: r.x * 2) })` |
| `df \|> arrange(x)` | `rows \|> list.sort(fn(a, b) { int.compare(a.x, b.x) })` |
| `df \|> summarise(total = sum(x))` | `rows \|> list.map(fn(r) { r.x }) \|> int.sum` |
| `df \|> group_by(k)` | `rows \|> list.group(fn(r) { r.k })` |

(The `Row(..r, y: ...)` syntax builds an updated copy of a record. It's in
Chapter 5. Chapter 7 is entirely about data wrangling like this.)

The difference from R is where the functions come from: dplyr verbs know
about data frames, while Gleam's `list` functions know nothing about your
data and take a function that does. That's the higher-order style. Generic
machinery (`map`, `filter`, `sort`, `group`) plus small functions that say
what you mean.

## Functions as data

Since functions are values, you can put them in a list. Here's a text
cleaner whose steps are just data:

```gleam
{{#include ../../listings/ch04/functions/src/functions.gleam:functions_as_data}}
```

<span class="caption">Listing 4-8: A list of functions, applied in order with `list.fold`</span>

`list.fold` walks the list, carrying an accumulator. It starts with `text`
and replaces it with `step(acc)` at each step. (Chapter 6 shows how `fold`
works inside.) Adding a cleaning step is now a one-line change to a list,
no new control flow needed. This "behaviour as data" pattern turns up
everywhere: middleware in web servers (Chapter 17), validation rules,
plugin systems.

## Summary

- Functions are values with types like `fn(Int) -> String`.
- Labelled arguments make calls self-documenting; `label:` is shorthand
  for `label: label`.
- Anonymous functions and closures capture their surroundings, safely,
  because nothing changes.
- Higher-order functions take or return functions; type variables like `a`
  make them generic.
- Captures (`f(_, x)`) are a shorthand for one-argument anonymous functions.
- `a |> f(b)` is `f(a, b)`; `a |> f(b, _)` fills the hole instead.

## Exercises

```console
$ ./gleamings 4
```

Eight exercises: applying functions repeatedly, building adders, composing
functions, a slug pipeline, a list of transformations, counting with a
predicate, labelled arguments, and captures.

## Rate yourself

<div class="skill-check" data-skill="functions"></div>

## Review

<details class="predict">
<summary>From Chapter 3: is this a mutation? <code>let total = total + 1</code></summary>

No. It's shadowing: a new binding called `total` hides the old one from
then on. The old value still exists unchanged, and a closure created earlier
that refers to `total` still sees the old value.

</details>

<details class="predict">
<summary>From Chapter 3: why can Gleam share list cells between lists safely?</summary>

Because no list can ever be modified. If one could, changing it would also
change every list that shares its cells. That's the aliasing bug from the
start of Chapter 3.

</details>

<details class="predict">
<summary>From Chapter 2: what does <code>let assert Ok(x) = something</code> do when <code>something</code> is an <code>Error</code>?</summary>

It crashes the program (strictly, the current process; more on that in
Chapter 13). `let assert` is for patterns you're certain will match.

</details>
