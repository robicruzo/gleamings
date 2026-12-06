# Lists and Recursion

Gleam has no `for` and no `while`. If you're coming from Python, that's
probably the single biggest "wait, *what*?" in the language. This chapter
shows what replaces loops (**recursion**), why it's not as alien as it
sounds, and how the familiar tools (`map`, `filter`, `fold`) are built from
it. By the end, you'll rarely write recursion by hand, but you'll know
exactly what the library functions are doing, and you'll be able to reach for
recursion when they don't fit.

## A list is a recursive type

In Chapter 0 you saw that a Gleam list is a chain of cells. Here's the
precise definition: **a list is either empty, or it's one element followed by
another list.** If you wrote it as a custom type from Chapter 5, it would
look like this:

```gleam
type List(a) {
  Empty                 // written []
  Cons(a, List(a))      // written [first, ..rest]
}
```

The type refers to itself, which makes it a **recursive type**. The list
patterns `[]` and `[first, ..rest]` are just the two variants.

That definition tells you how to write *any* function on a list: handle the
empty case, and handle the "one element plus the rest" case, using the same
function on the rest.

## Your first recursive function

<span class="filename">Filename: src/recursion.gleam</span>

```gleam
{{#include ../../listings/ch06/recursion/src/recursion.gleam:length}}
```

<span class="caption">Listing 6-1: The length of a list, recursively</span>

Read it as two facts:

- the length of an empty list is 0;
- the length of a non-empty list is 1 more than the length of the rest.

That's a *definition*, not a sequence of steps. The trick to writing
recursive functions is to **trust the recursive call**. When you write
`length(rest)`, don't trace it all the way down. Assume it correctly returns
the length of the rest (the function you're writing will make sure it does)
and ask only "given that, what do I return?"

Here's the same shape, summing numbers:

```gleam
{{#include ../../listings/ch06/recursion/src/recursion.gleam:sum}}
```

<span class="caption">Listing 6-2: Summing a list</span>

If you *do* want to trace it, here's `sum([1, 2, 3])`:

```text
sum([1, 2, 3])
= 1 + sum([2, 3])
= 1 + (2 + sum([3]))
= 1 + (2 + (3 + sum([])))
= 1 + (2 + (3 + 0))
= 6
```

## Tail calls and accumulators

Notice the shape of that trace: it grows wider before it shrinks, because
each `+` has to wait for the recursive call to come back. Every pending `+`
uses a little memory.

The alternative is to carry the running total along as an argument, the
way `play` carried `attempt` in Chapter 2:

```gleam
{{#include ../../listings/ch06/recursion/src/recursion.gleam:sum_tail}}
```

<span class="caption">Listing 6-3: Tail-recursive sum with an accumulator</span>

```text
sum_loop([1, 2, 3], 0)
= sum_loop([2, 3], 1)
= sum_loop([3], 3)
= sum_loop([], 6)
= 6
```

Now the recursive call is the **last thing** `sum_loop` does: nothing is
waiting for its result. That's a **tail call**, and the BEAM runs it as a
jump, in constant memory. A tail-recursive function *is* a loop. The
accumulator is the loop variable, and each call is one iteration.

The convention is a public function with a clean signature (`sum_tail`)
that calls a private helper with the extra accumulator argument. The helper
is often called `something_loop` or `do_something`.

<div class="box">

**Do I always need tail recursion?** Less often than you'd think. Python
stops at 1,000 nested calls, but the BEAM grows a process's stack as needed,
so the body-recursive `sum` above happily handles a million-element list (the
listings test it). Use the accumulator style when the input can be huge or
unbounded (a loop that runs forever, like a server's main loop, *must* be
tail recursive), and use whichever reads more clearly otherwise.

</div>

## Building lists backwards

Here's `map`, written by hand with an accumulator:

```gleam
{{#include ../../listings/ch06/recursion/src/recursion.gleam:map}}
```

<span class="caption">Listing 6-4: `map` and `reverse` with accumulators</span>

Why `reverse(acc)` at the end? Because we can only add to the *front* of a
list cheaply. Walking `[1, 2, 3]` and prepending each result builds
`[f(3), f(2), f(1)]`. Reversing once at the end is a single fast pass. This
"accumulate backwards, reverse at the end" pattern is everywhere in
functional code. It's how `gleam/list` itself is written.

`filter` is the same idea with a decision in the middle:

```gleam
{{#include ../../listings/ch06/recursion/src/recursion.gleam:filter}}
```

<span class="caption">Listing 6-5: `filter`, by hand</span>

## `fold`: the loop to rule them all

Look at `sum_loop`, `map_loop`, `filter_loop`, and `reverse_loop` side by
side. They all walk a list, carry an accumulator, update it at each element,
and return it at the end. Only the update differs. Pull the update out as a
function argument and you get **fold** (called `reduce` in Python's
`functools`, and `Reduce`/`purrr::reduce` in R):

```gleam
{{#include ../../listings/ch06/recursion/src/recursion.gleam:fold}}
```

<span class="caption">Listing 6-6: `fold` and four things you can do with it</span>

<details class="predict">
<summary>Predict: what does <code>fold_examples()</code> return?</summary>

<span class="answer-label">Answer:</span> `#(14, 5, [5, 1, 4, 1, 3], "31415")`.
The sum; the maximum; the list reversed (prepending each element to the
accumulator reverses it); and the digits concatenated in order.

</details>

`fold` can express any loop over a list that produces a single result. When
you catch yourself about to write a recursive helper with an accumulator,
ask whether it's a fold. It usually is.

## More list patterns

List patterns can look more than one element deep:

```gleam
{{#include ../../listings/ch06/recursion/src/recursion.gleam:patterns}}
```

<span class="caption">Listing 6-7: A tour of list patterns</span>

`[x]` matches exactly one element, `[x, y]` exactly two, `[0, ..]` any list
starting with zero, and `[first, second, ..rest]` two or more. Patterns are
tried top to bottom, so `[0, 1, 2]` is "starts with zero", not the generic
case.

Looking at two elements at once is the trick behind a lot of sequence
problems:

```gleam
{{#include ../../listings/ch06/recursion/src/recursion.gleam:pairs}}
```

<span class="caption">Listing 6-8: Consecutive differences</span>

## Recursion beyond lists

Recursion isn't just for lists. Anything defined in terms of a smaller
version of itself works the same way:

```gleam
{{#include ../../listings/ch06/recursion/src/recursion.gleam:numbers}}
```

<span class="caption">Listing 6-9: Recursion on numbers: a countdown and Euclid's algorithm</span>

And here's a type that's recursive in two directions at once: a binary
search tree, the classic interview data structure, in about thirty lines:

<span class="filename">Filename: src/tree.gleam</span>

```gleam
{{#include ../../listings/ch06/recursion/src/tree.gleam:tree}}
```

<span class="caption">Listing 6-10: An immutable binary search tree</span>

Compare this with how you'd write a BST in Python: a `Node` class with
mutable `left` and `right` pointers, careful pointer surgery in `insert`, and
`None` checks everywhere. Here, `insert` never changes a tree. It returns a
new tree that *shares* every subtree it didn't need to touch. The old tree is
still valid, which is wonderful when you need undo, history, or concurrent
readers.

Building a tree from a list is a fold in disguise:

```gleam
{{#include ../../listings/ch06/recursion/src/tree.gleam:from_list}}
```

<span class="caption">Listing 6-11: Inserting every element of a list</span>

(Try rewriting `from_list` with your `fold` from Listing 6-6. It's one line.)

## When to write recursion yourself

In everyday Gleam you'll use `gleam/list` (next chapter) for nearly all
list processing, because `list.map(xs, f)` says *what* you mean more clearly
than a hand-written loop. Write recursion yourself when:

- you're walking a structure that isn't a list (trees, nested data, your own
  recursive types);
- the loop has several pieces of state that evolve together;
- you need to stop early in a way that `fold` makes awkward (though look at
  `list.fold_until` and `list.find` first);
- you're writing a long-running loop, like a process waiting for messages
  (Chapter 13).

## Summary

- A list is either `[]` or `[first, ..rest]`; functions on lists handle
  both cases.
- Trust the recursive call: assume it works on the smaller input and decide
  what to do with its result.
- A call in tail position runs in constant memory. Accumulators turn
  recursion into loops.
- Build lists backwards with `[x, ..acc]` and `reverse` once at the end.
- `fold` captures the general "walk and accumulate" loop; `map`, `filter`,
  `sum`, and `reverse` are all folds.
- Recursive custom types like trees are processed by functions that recurse
  on each recursive field.

## Exercises

```console
$ ./gleamings 6
```

Eleven exercises, deliberately without `gleam/list`: product, count, last,
reverse with an accumulator, `zip_with`, removing consecutive duplicates,
digits of a number, Collatz steps, tree sum, tree depth, and run-length
encoding.

## Rate yourself

<div class="skill-check" data-skill="recursion"></div>

## Review

<details class="predict">
<summary>From Chapter 5: why prefer listing every variant over a catch-all <code>_</code> branch?</summary>

With explicit variants, adding a new variant to the type makes every `case`
that doesn't handle it fail to compile, so the compiler finds every place to
update. A `_` branch silently swallows the new variant.

</details>

<details class="predict">
<summary>From Chapter 5: what does <code>Book(..book, year: 2001)</code> do to <code>book</code>?</summary>

Nothing. It builds a new `Book` with every field copied from `book` except
`year`.

</details>

<details class="predict">
<summary>From Chapter 4: what is the type of <code>fn(x) { x &gt; 3 }</code>?</summary>

`fn(Int) -> Bool`. The compiler infers that `x` is an Int from the `>`
operator, which only works on Ints.

</details>
