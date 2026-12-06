# Variants: Types with Alternatives

## A type that is one of several things

A record says a value has *all* of these fields. Often what you need is a
value that is *one of* several shapes:

<span class="filename">Filename: src/shapes.gleam</span>

```gleam
{{#include ../../listings/ch05/custom_types/src/shapes.gleam:shape}}
```

<span class="caption">Listing 5-7: A custom type with two variants</span>

A `Shape` is either a `Circle` (with a radius) or a `Rectangle` (with a width
and a height). Each variant is its own constructor with its own fields.
These are called **sum types**, **tagged unions**, or **algebraic data types**,
depending on who you ask. Python has no direct equivalent. The closest is a
base class with subclasses plus a lot of `isinstance` checks, and nothing
stops someone from forgetting one of the subclasses.

`area` uses `case` to ask which variant it has, binding the fields as it
goes. And here's the payoff. Suppose that next month someone adds triangles:

```gleam,does_not_compile
{{#include ../../listings/ch05/broken/new_variant/src/custom_types.gleam}}
```

```text
{{#include ../../listings/ch05/broken/new_variant/output.txt}}
```

The program doesn't compile until every `case` on `Shape` in the whole
codebase handles triangles. In a large Python project, adding a new subclass
means grepping and praying. In Gleam the compiler gives you a to-do list.
This is why Gleam programmers lean on custom types so much: **they turn
"remember to update all the places" into a compiler error.**

<div class="box">

**Avoid the catch-all when you can.** A final `_ -> ...` branch makes a
`case` exhaustive, but it also makes it *silently accept* new variants. If
`area` had ended with `_ -> 0.0`, adding `Triangle` would have compiled fine,
and every triangle would have had an area of zero. When matching on your own
custom types, list the variants explicitly so the compiler can warn you
later.

</div>

## Enums are just variants without fields

A variant doesn't need any fields:

<span class="filename">Filename: src/patterns.gleam</span>

```gleam
{{#include ../../listings/ch05/custom_types/src/patterns.gleam:enum}}
```

<span class="caption">Listing 5-8: An enum-style type and alternative patterns</span>

`Saturday | Sunday ->` is an **alternative pattern**: the branch runs if
either matches.

You've been using types like this all along. `Bool` is defined, in effect,
as `type Bool { True False }`, and `Order` from Chapter 2 is
`type Order { Lt Eq Gt }`. They aren't special built-ins, just custom types
from the standard library.

## The pattern toolbox

Patterns can do a lot more than pick a variant. Here are the forms you'll
use most.

**Literals and variables.** `0` matches only zero; a name matches anything
and binds it.

**Guards** add a condition to a pattern:

```gleam
{{#include ../../listings/ch05/custom_types/src/patterns.gleam:guards}}
```

<span class="caption">Listing 5-9: Guards</span>

Guards can use comparisons, arithmetic, `&&`, `||`, `!`, field access, and
constants. They **can't call functions**, so `n if is_prime(n)` doesn't
compile. Compute the value first and match on that instead.

**Several subjects at once.** `case` can match multiple values, separated by
commas:

```gleam
{{#include ../../listings/ch05/custom_types/src/patterns.gleam:tuples}}
```

<span class="caption">Listing 5-10: FizzBuzz by matching two values at once</span>

Read the patterns as a little truth table. It's the clearest FizzBuzz you'll
ever write.

**String prefixes.** `"Dr. " <> surname` matches any string that *starts
with* `"Dr. "` and binds the rest:

```gleam
{{#include ../../listings/ch05/custom_types/src/patterns.gleam:strings}}
```

<span class="caption">Listing 5-11: Matching on the start of a string</span>

**`as` names a whole matched value**, and **alternatives can bind
variables** as long as every alternative binds the same names with the same
types:

```gleam
{{#include ../../listings/ch05/custom_types/src/patterns.gleam:as}}
```

<span class="caption">Listing 5-12: `as`, and alternatives that bind variables</span>

<details class="predict">
<summary>Predict: what is <code>describe_coordinates(#(0, 3))</code>?</summary>

<span class="answer-label">Answer:</span> `"#(0, 3) is on an axis, 3 away"`.
`#(0, 0)` doesn't match. In the second branch, `#(x, 0)` doesn't match (the
second element is 3), but the alternative `#(0, x)` does, binding `x = 3`
and `p = #(0, 3)`.

</details>

**Lists** have their own patterns (`[]`, `[x]`, `[first, ..rest]`). They're
the heart of Chapter 6.

## Shared fields

When every variant of a type has a field with the same name and type, you
can access it with `.` without matching first:

```gleam
pub type Pet {
  Dog(name: String, good_boy: Bool)
  Cat(name: String, lives: Int)
}

pub fn name(pet: Pet) -> String {
  pet.name    // works: every variant has a `name: String`
}

pub fn lives(pet: Pet) -> Int {
  pet.lives   // doesn't compile: a Pet might be a Dog, and dogs don't have lives
}
```

The compiler is smart about this. Inside a `case` branch that matched `Cat`,
or right after `let pet = Cat("Tom", 9)`, it knows `pet` is a `Cat` and
lets you write `pet.lives`. Only when the variant is unknown do you have to
match first.

## Exhaustiveness, one more time

Every `case` must handle every possible value. Combined with custom types,
this means:

1. You **can't forget a case**. The compiler lists what's missing, and
   your editor's "Add missing patterns" action writes the branches for you.
2. You **can't access a field that doesn't exist for this variant**, because
   you only get a variant's fields by matching on that variant.
3. You **can refactor fearlessly**. Add, remove, or rename a variant, and
   the compiler points at every line that needs to change.

Python has added `match` statements and type checkers like mypy can check some
of this, but in Gleam it's guaranteed, on every line of every program.
