# Making Illegal States Unrepresentable

This section is about *design*, not syntax. It's the habit that separates
people who write Gleam from people who write Python in Gleam.

## The problem

Here's how an online order might look in a typical Python codebase:

```python
order = {
    "status": "shipped",        # "pending" | "paid" | "shipped" | "cancelled"
    "items": [...],
    "payment_id": None,         # set when paid
    "tracking_number": "1Z999", # set when shipped
    "cancel_reason": None,      # set when cancelled
}
```

Look at what this allows. An order that's "shipped" with no payment ID. A
"pending" order with a tracking number. A "cancelled" order with no reason.
A status of `"shiped"`. Each of those is a bug waiting to happen, and every
function that touches an order has to defend against all of them, or trust
that nobody ever made one.

Count the states. Four statuses, and three optional fields that can each be
present or missing: 4 × 2 × 2 × 2 = **32 representable states**, of which
**4 are valid**. The data structure allows 28 kinds of nonsense.

## The fix: give each state exactly the data it needs

<span class="filename">Filename: src/orders.gleam</span>

```gleam
{{#include ../../listings/ch05/custom_types/src/orders.gleam:order}}
```

<span class="caption">Listing 5-13: One variant per state, each carrying only its own data</span>

Now a `Shipped` order *has* a tracking number and a payment ID, because the
constructor requires them. A `Pending` order *can't* have a tracking number,
because the variant has no field for one. A misspelled status is a compile
error. The type allows exactly the four valid shapes and nothing else.

The rules about which transitions are allowed become ordinary functions:

```gleam
{{#include ../../listings/ch05/custom_types/src/orders.gleam:transitions}}
```

<span class="caption">Listing 5-14: State transitions as functions that may fail</span>

Notice what `ship` *doesn't* have to do: check whether there's a payment ID,
whether the status string is valid, or whether a tracking number already
exists. Those questions can't come up. All it decides is the actual business
rule: "only paid orders ship".

## A pattern you'll see everywhere

User interfaces load data, and data loading has four states. The "Python"
way is three separate fields:

```python
is_loading = False
data = None
error = None
```

That's 2 × 2 × 2 = 8 combinations, and things like "loading *and* errored
*and* has data" are possible. Here's the Gleam way:

```gleam
{{#include ../../listings/ch05/custom_types/src/orders.gleam:remote}}
```

<span class="caption">Listing 5-15: A generic type for data that comes from somewhere else</span>

`RemoteData(data, error)` is a **generic** custom type: `data` and `error`
are type parameters, so it works for any kind of data and error. Notice how
`status_line` gets to treat "loaded, but the list is empty" as its own case,
just by writing the pattern `Loaded([])`.

The standard library's `Result(value, error)` is exactly this kind of type,
with two variants. Chapter 8 is all about it.

## How to apply this

When you design a type, ask:

1. **What are the distinct situations?** Each one is a variant.
2. **What data exists in each situation?** That data goes in *that variant
   only*.
3. **Are any combinations of fields invalid?** If so, you have hidden
   variants. Split them out.
4. **Is there a `Bool` field that changes which other fields make sense?**
   That `Bool` wants to be two variants.

A good custom type is the best documentation your code can have, and unlike
documentation, the compiler keeps it true.

## Summary

- **Records** group named fields: `Book(title:, author:, ...)`. Read fields
  with `.`, update with `Book(..book, field: new)`.
- **Variants** model alternatives: `Circle(..) | Rectangle(..)`. Enum-style
  variants have no fields.
- **Patterns** match literals, variants, tuples, string prefixes, and lists,
  with guards, alternatives, and `as`.
- **Exhaustiveness checking** turns forgotten cases into compile errors.
  Prefer listing variants over `_` so that adding a variant is caught.
- **Make illegal states unrepresentable**: give each situation its own
  variant carrying exactly the data it needs.

## Exercises

```console
$ ./gleamings 5
```

Nine exercises covering perimeters, temperature conversion, record updates,
a text-adventure command parser, guards, a traffic-light state machine,
tuple patterns, access rules, and areas with Heron's formula.

## Rate yourself

<div class="skill-check" data-skill="types"></div>

## Review

<details class="predict">
<summary>From Chapter 4: what does <code>string.append(_, "!")</code> evaluate to?</summary>

A function of one argument, `fn(s) { string.append(s, "!") }`. It's a
function capture.

</details>

<details class="predict">
<summary>From Chapter 4: rewrite <code>f(g(h(x), 1), 2)</code> as a pipeline.</summary>

`x |> h |> g(1) |> f(2)`. Each piped value becomes the first argument.

</details>

<details class="predict">
<summary>From Chapter 3: what's wrong with <code>let [first, ..] = names</code>?</summary>

It doesn't compile: `let` only accepts patterns that always match, and this
one fails on an empty list. You'd need `let assert` (which crashes on an
empty list) or, much better, a `case` that handles the empty case.

</details>
