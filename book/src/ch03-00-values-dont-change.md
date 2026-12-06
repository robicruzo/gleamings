# Values Don't Change

Here's a bug that has bitten every Python programmer:

```python
def add_item(cart, item):
    cart.append(item)
    return cart

my_cart = ["milk"]
your_cart = add_item(my_cart, "eggs")
print(my_cart)   # ['milk', 'eggs']  ← wait, what?
```

`add_item` *looked* like it returned a new cart, but it changed the one you
passed in. Now `my_cart` and `your_cart` are the same list, and anything
that changes one changes the other. Somewhere else in a large program,
someone is holding a reference to that list and is about to be very
surprised.

Python makes you keep track of which functions change their arguments
(`list.sort()` does, `sorted()` doesn't), which objects are shared, and when
to make defensive copies. That bookkeeping is a constant source of bugs.

**Gleam removes the whole category: no value can ever change.** Not lists,
not dicts, not records, nothing. This chapter is about what that means, why
it's not as restrictive as it sounds, and how it changes the way you think.

## `let` binds a name to a value

```gleam
let total = 0
```

This doesn't create a box called `total` that holds a 0 and can later hold
something else. It gives the value `0` a name. Try to put something else in
the box:

```gleam,does_not_compile
{{#include ../../listings/ch03/broken/reassign/src/values.gleam}}
```

```text
{{#include ../../listings/ch03/broken/reassign/output.txt}}
```

There isn't even a syntax for reassignment. What you *can* do is bind the
same name again with a new `let`:

```gleam
{{#include ../../listings/ch03/values/src/values.gleam:shadowing}}
```

<span class="caption">Listing 3-1: Shadowing a name, step by step</span>

That's **shadowing**: each `let message` creates a *new* binding that hides
the previous one from that point on. It reads like mutation, and it's
handy for step-by-step transformations like this, but nothing was changed.
Here's the proof:

```gleam
{{#include ../../listings/ch03/values/src/values.gleam:closure}}
```

<span class="caption">Listing 3-2: Shadowing doesn't change the original value</span>

<details class="predict">
<summary>Predict: what does <code>shadowing_is_not_mutation()</code> return?</summary>

<span class="answer-label">Answer:</span> `#(1, 2)`. The function `get_x`
captured the binding `x = 1` when it was created. The second `let x = 2` made
a different binding with the same name. The first `x` still exists and is
still `1`; it's just no longer visible by that name after line 3.

In Python, a closure that reads a variable sees its *current* value, so the
equivalent code would give `(2, 2)`.

</details>

## Updating means making something new

So how do you add an item to a cart? You make a new cart:

```gleam
{{#include ../../listings/ch03/values/src/values.gleam:cart}}
```

<span class="caption">Listing 3-3: The cart example, in Gleam</span>

`cart_demo()` returns `#(["milk"], ["eggs", "milk"])`. `my_cart` is
untouched, *guaranteed*. You don't need to read `add_item` to know that. No
function, anywhere, can change a value you hold.

"But isn't copying everything slow?" It would be, if Gleam copied. It
doesn't. Remember the linked list from Chapter 0: `[item, ..cart]` makes
**one** new cell that points at the existing list. `your_cart` *shares* all
of `my_cart`'s cells:

```text
your_cart ──▶ ["eggs"] ──┐
                         ▼
my_cart ──────────────▶ ["milk"] ──▶ (end)
```

Sharing is only safe because nothing can change. If `my_cart` could be
modified, `your_cart` would change too, which is exactly the Python bug.
Gleam's dicts and sets work the same way: "inserting" builds a new version
that shares almost all of its structure with the old one. These are called
**persistent data structures**, and they're why immutable languages aren't
slow.

<div class="box">

**Why does this matter so much on the BEAM?** In Chapter 13 you'll run
thousands of processes at the same time. In most languages, two threads
sharing a mutable dictionary need locks, and forgetting a lock produces the
worst bugs in computing: rare, unreproducible, data-corrupting. On the BEAM
there's nothing to lock, because nothing can change. Immutability isn't a
style preference here. It's what makes the concurrency model work.

</div>

## Everything is an expression

In Python, `if` is a *statement*: it does things, but it doesn't produce a
value. In Gleam, almost everything produces a value, so you can bind the
result of a `case` or a block to a name:

```gleam
{{#include ../../listings/ch03/values/src/values.gleam:expressions}}
```

<span class="caption">Listing 3-4: `case` and blocks are expressions</span>

Two habits fall out of this:

- **Name intermediate results.** Instead of one mutable variable that's set
  in different branches (`shipping = 0 ... if ...: shipping = 5`), you bind
  each result exactly once, right where it's computed. Every name has one
  value, and you can see it at the point it's defined.
- **Use blocks to keep helpers local.** `item_word` only exists inside the
  block that builds `summary`. Names declared in a block vanish at its
  closing brace:

```gleam,does_not_compile
{{#include ../../listings/ch03/broken/block_scope/src/values.gleam}}
```

```text
{{#include ../../listings/ch03/broken/block_scope/output.txt}}
```

## Constants

Values that never change *and* are known when you write the code can live at
the top level of a module, with `const`:

```gleam
{{#include ../../listings/ch03/values/src/values.gleam:constants}}
```

<span class="caption">Listing 3-5: Module constants</span>

`pub const` makes a constant visible to other modules. Constants can hold
literals, lists, tuples, records, and references to other constants, but not
the results of function calls.

## Taking values apart with `let`

`let` doesn't only bind names. Its left-hand side is a **pattern**, the same
kind of pattern `case` uses, so it can take a value apart:

```gleam
{{#include ../../listings/ch03/values/src/values.gleam:destructuring}}
```

<span class="caption">Listing 3-6: Destructuring tuples with `let`</span>

A name starting with `_` (or just `_` on its own) means "I know there's a
value here, and I don't need it." The compiler warns you about unused
variables, and the underscore tells it that this one is deliberate.

A plain `let` only accepts patterns that *always* match. `let #(x, y) = point`
is fine because every 2-tuple fits. A pattern that might not match, like
taking the first element of a list that could be empty, needs `let assert`,
which crashes if it doesn't match. You met it in Chapter 2, and Chapter 8
explains when crashing is the right call.

## Type annotations

The compiler infers every type, but you can annotate a binding when it helps
the reader (or helps you pin down a confusing type error):

```gleam
{{#include ../../listings/ch03/values/src/values.gleam:annotations}}
```

<span class="caption">Listing 3-7: Annotating bindings</span>

`List(_)` is a *partial* annotation: "it's a list of *something*, you work
out what." Annotations are checked, not trusted: annotate a list of Ints as
`List(String)` and you get a compile error, not a silent lie. That's
different from Python's type hints, which the interpreter ignores at runtime.

The convention: **annotate every top-level function** (arguments and return
type), and **rarely annotate `let`s**.

## Purity

A function is **pure** if its result depends only on its arguments and it
does nothing else: no printing, no reading files, no randomness, no clock.
Call it twice with the same arguments and you get the same answer, every
time. That property has a name, **referential transparency**: you can
replace any call to a pure function with its result without changing what
the program does.

Pure functions are easy to test (no setup, no mocks), easy to reason about
(the signature tells you almost everything), and safe to run in parallel.

Gleam doesn't *force* functions to be pure. `io.println` is an ordinary
function, and any function can call it. But immutability gets you most of
the way: a Gleam function can't secretly change its arguments or a global
variable, because neither is possible. The remaining side effects (I/O,
randomness, time, messages to other processes) are easy to spot, and
Chapter 2's "functional core, imperative shell" keeps them at the edges.

## Summary

- `let` binds a name to a value. Nothing is ever reassigned or mutated.
- Shadowing (`let x = f(x)`) creates a new binding; closures still see the
  old one.
- "Changing" a value means building a new one, which is cheap because
  immutable structures share their parts.
- `case` and blocks are expressions: bind their results instead of setting
  variables in branches.
- `const` holds module-level constants; `let` patterns take values apart.
- Annotate top-level functions; let inference handle the rest.

## Exercises

```console
$ ./gleamings 3
```

Six exercises: shadowing in practice, `split_once` with `case`, destructuring
a triple, an immutable cart, a clock formatter built from small `let`s, and
version bumping.

## Rate yourself

<div class="skill-check" data-skill="basics"></div>

## Review

<details class="predict">
<summary>From Chapter 2: why did <code>play</code> take <code>attempt</code> as an argument instead of keeping a counter?</summary>

Because there's no way to change a variable. State that evolves is passed
along as arguments: each recursive call receives the new value
(`attempt + 1`). This is the general replacement for mutable loop counters.

</details>

<details class="predict">
<summary>From Chapter 0: what's the difference between <code>7 / 2</code> and <code>7.0 /. 2.0</code>?</summary>

`7 / 2` is integer division and gives `3`; `7.0 /. 2.0` is float division and
gives `3.5`. They're different operators because Gleam never converts between
Int and Float for you.

</details>
