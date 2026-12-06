# Generics, Modules, and Opaque Types

Small programs fit in one file. Real programs need structure: code split
into modules, data structures that work for any element type, and
boundaries that stop other code from breaking your invariants. This chapter
covers the three Gleam features for that, using a small library of data
structures in `listings/ch09/toolkit`.

## Generic types

You've been *using* generic types all along: `List(a)`, `Result(value,
error)`, `Dict(k, v)`. Defining your own works the same way. Put type
parameters after the type name:

<span class="filename">Filename: src/toolkit/stack.gleam</span>

```gleam
{{#include ../../listings/ch09/toolkit/src/toolkit/stack.gleam:stack}}
```

<span class="caption">Listing 9-1: A generic stack</span>

`Stack(a)` is a stack of *something*. A `Stack(Int)` holds Ints, a
`Stack(String)` holds Strings, and the compiler keeps them apart: you can't
push a String onto a `Stack(Int)`. The functions are generic too. `push`
works for every `a`, and the signature promises the item you push has the
same type as the items already there.

Type parameters are lowercase names. By convention they're single letters
(`a`, `b`) for "anything", or descriptive words (`value`, `error`, `key`)
when the role matters.

## Polymorphism without type classes

In Python, "anything with a `.speak()` method" is how you write code that
works for many types. Duck typing. Rust has traits, Java has interfaces,
Haskell has type classes. **Gleam has none of these.** That surprises
everyone, so here's how Gleam code gets the same flexibility: **pass the
behaviour in as a function.**

You've already seen it. `list.sort` doesn't need a "comparable" interface.
You pass it a comparison function. When the behaviour is more than one
function, bundle the functions in a record:

<span class="filename">Filename: src/toolkit/combine.gleam</span>

```gleam
{{#include ../../listings/ch09/toolkit/src/toolkit/combine.gleam:combiner}}
```

<span class="caption">Listing 9-2: A record of behaviour, passed explicitly</span>

`combine_all` works for any type, as long as you hand it a `Combiner` for
that type. (Mathematicians call this structure a *monoid*; you don't need to
remember that.) The behaviour is just a value, so you can have several for
the same type (`sum` and `product` for Ints) without any of the "which
instance applies?" puzzles type classes bring.

It's more explicit than duck typing: you write `using: combine.sum`. In
exchange, there's no magic. You can always see exactly which behaviour is
being used, and you can build new ones at runtime.

## Modules

Every file in `src/` is a module named after its path:

```text
src/
├── toolkit.gleam            → module `toolkit`
└── toolkit/
    ├── combine.gleam        → module `toolkit/combine`
    ├── email.gleam          → module `toolkit/email`
    ├── queue.gleam          → module `toolkit/queue`
    └── stack.gleam          → module `toolkit/stack`
```

Everything is **private by default**. Only `pub` functions, types,
constants, and constructors are visible to other modules. Here's every
import style you'll meet:

<span class="filename">Filename: src/toolkit.gleam</span>

```gleam
{{#include ../../listings/ch09/toolkit/src/toolkit.gleam:imports}}
```

<span class="caption">Listing 9-3: Import forms</span>

- `import gleam/io` gives qualified access: `io.println`. The name is the
  last path segment. This is the default, and the best choice for functions.
- `import toolkit/combine.{type Combiner, Combiner}` also brings the *type*
  `Combiner` (for annotations) and the *constructor* `Combiner` (for building
  and matching) into scope unqualified. Unqualified imports are idiomatic for
  types and constructors and rarer for functions.
- `import toolkit/queue.{type Queue} as q` renames the module, so its
  functions are `q.push` and friends. Use it to resolve clashes or shorten
  long names.

Gleam has no wildcard imports (`from x import *`). Every name in a file can
be traced to its source.

<div class="box">

**Structuring a project.** A typical application has a top-level module
named after the project (`src/app.gleam`, with `main`) and a folder of
modules under `src/app/`. Modules under `src/app/internal/` are treated as
internal: they're left out of your published documentation and aren't meant
to be imported by other packages. Keep modules about one *thing* (a type and its
functions) rather than one *kind* of thing (no `utils.gleam`).

</div>

## Type aliases

A type alias gives an existing type a new name:

```gleam
{{#include ../../listings/ch09/toolkit/src/toolkit.gleam:alias}}
```

<span class="caption">Listing 9-4: A type alias</span>

An alias is interchangeable with the type it names: an `Inbox` *is* a
`Queue(String)`. Aliases are for readability. If you want the compiler to
keep two things apart (say, `UserId` and `OrderId`, both wrapping Ints), you
need a real custom type instead.

## Opaque types

Here's a problem. We want an `Email` type, so that functions can demand
"a valid email address" in their signature instead of "some string, I
hope". But if anyone can write `Email("not an email")`, the type guarantees
nothing.

**Opaque types** solve this. An opaque type's constructors are private to its
module, even though the type itself is public:

<span class="filename">Filename: src/toolkit/email.gleam</span>

```gleam
{{#include ../../listings/ch09/toolkit/src/toolkit/email.gleam:email}}
```

<span class="caption">Listing 9-5: An opaque type with a smart constructor</span>

Other modules can use the type `Email` in their signatures, but they can't
build one or look inside it:

```gleam,does_not_compile
{{#include ../../listings/ch09/broken/opaque/src/toolkit.gleam}}
```

```text
{{#include ../../listings/ch09/broken/opaque/output.txt}}
```

The only way to get an `Email` is `email.parse`, which validates. So **every
`Email` in the whole program is valid**, and a function that takes one never
has to check again. The pattern is called a **smart constructor**, and it's
the module-level version of "make illegal states unrepresentable": the
invariant is checked once, at the boundary, and then the type carries the
proof. (The `panic` in `domain` is a legitimate use of crashing, as described
in Chapter 8: it can only fire if this module itself has a bug.)

## Opaque types hide representation

The other job of opaque types is letting you change your mind about how data
is stored. Here's a queue, the first-in-first-out kind you'd use for a
breadth-first search. Built naively on a list, adding to the back is slow,
because lists are only fast at the front. The classic functional solution
uses *two* lists:

<span class="filename">Filename: src/toolkit/queue.gleam</span>

```gleam
{{#include ../../listings/ch09/toolkit/src/toolkit/queue.gleam:queue}}
```

<span class="caption">Listing 9-6: A two-list queue behind an opaque type</span>

Pushing is a prepend onto `back`, which is fast. Popping takes from `front`, also
fast. Only when `front` is empty do we reverse `back`, and since each item is
reversed at most once in its life, the average cost per operation stays
constant. (This is called *amortised* constant time.)

Because the type is opaque, no other module can depend on the
`front`/`back` split. If we later found a better representation, we could
swap it in without changing a single caller.

<details class="predict">
<summary>Predict: push a, b, c; pop once; push d. What does <code>to_list</code> return, and what are <code>front</code> and <code>back</code> internally?</summary>

<span class="answer-label">Answer:</span> `["b", "c", "d"]`. After three
pushes, `front = []` and `back = ["c", "b", "a"]`. The pop finds `front`
empty, reverses `back` into `front = ["a", "b", "c"]`, and takes `"a"`,
leaving `front = ["b", "c"]`. Pushing `d` gives `back = ["d"]`. `to_list`
appends `front` to the reversed `back`.

</details>

## Documentation

`///` comments document the item below them, and `////` comments document
the whole module. Both support Markdown. Run `gleam docs build` and open
`build/dev/docs/<project>/index.html` to see HTML docs for your project,
in the same format as the docs for every package on
[hexdocs.pm](https://hexdocs.pm). Writing a `///` comment on every public
function is the norm in Gleam libraries, and it's a good habit for
applications too.

## Summary

- Custom types take type parameters: `Stack(a)`, `Pair(a, b)`.
- Gleam has no interfaces or type classes; pass behaviour as functions or
  records of functions.
- One file is one module; everything is private unless marked `pub`.
- Import modules qualified; import types and constructors unqualified when
  convenient; rename with `as`.
- Type aliases rename types; they don't create new ones.
- `pub opaque type` hides constructors: use smart constructors to enforce
  invariants, and to keep representation private.

## Exercises

```console
$ ./gleamings 9
```

Nine exercises: generic pairs, an opaque stack (push, peek, pop) that the
tests can only use through its API, an opaque `Percent` with a smart
constructor, a generic `max_by`, and `combine_all` with an explicit
`Combiner`.

## Rate yourself

<div class="skill-check" data-skill="modules"></div>

## Review

<details class="predict">
<summary>From Chapter 8: what does <code>use x &lt;- result.try(r)</code> desugar to?</summary>

`result.try(r, fn(x) { ...the rest of the block... })`. If `r` is an
`Error`, the rest never runs and the error is returned.

</details>

<details class="predict">
<summary>From Chapter 8: when is <code>let assert</code> the right choice in application code?</summary>

When the pattern can only fail if your own code has a bug (a broken
invariant, or a constant you control), or for startup configuration that
must be valid for the program to run at all. Expected failures like user
input get `Result`.

</details>

<details class="predict">
<summary>From Chapter 6: write the type of a function that folds a list of <code>a</code> into a single <code>b</code>.</summary>

`fn(List(a), b, fn(b, a) -> b) -> b`: the list, the initial accumulator,
and a function from (accumulator, element) to a new accumulator.

</details>
