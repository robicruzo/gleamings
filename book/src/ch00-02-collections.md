# Lists, Tuples, and Friends

## Lists

```gleam
let primes = [2, 3, 5, 7]
let words = ["functional", "programming"]
let empty = []
```

A list holds any number of values **of the same type**. `[1, "two"]`
doesn't compile. (Chapter 5 shows how to make a type that can be "an Int
*or* a String" when you really need one.)

A Gleam list is not a Python list. A Python list is an array: you can jump
to `xs[1000]` instantly and append to the end cheaply. A Gleam list is a
**singly linked list**: a chain of cells, each holding one value and a
pointer to the rest of the list.

```text
primes ──▶ [2] ──▶ [3] ──▶ [5] ──▶ [7] ──▶ (end)
```

That shape decides what's fast and what's slow:

| Operation | Cost | How |
|-----------|------|-----|
| Put something on the front | instant | `[1, ..primes]` |
| Look at the first element | instant | `list.first(primes)` or pattern matching |
| Find the length | walks the whole list | `list.length(primes)` |
| Get the element at position *n* | walks *n* cells | (rarely what you want) |
| Add to the end | copies the whole list | `list.append(primes, [11])` |

The `..` syntax builds a new list from a new first element and an existing
list:

```gleam
let rest = [2, 3]
let all = [1, ..rest]   // [1, 2, 3]
rest                    // still [2, 3]
```

Look at that last line. Making `all` didn't change `rest`. Nothing in Gleam
is ever changed in place, so `all` can simply *point at* `rest` as its tail
without copying it. Immutability makes sharing safe, and sharing makes
immutability cheap. Chapter 3 is all about this.

There's no `primes[0]` indexing syntax. You'll mostly process lists as a
whole with functions from `gleam/list`:

```gleam
list.length([1, 2, 3])               // 3
list.reverse([1, 2, 3])              // [3, 2, 1]
list.contains([1, 2, 3], 2)          // True
list.map([1, 2, 3], fn(x) { x * 10 }) // [10, 20, 30]
list.filter([1, 2, 3, 4], int.is_even) // [2, 4]
list.first([1, 2, 3])                // Ok(1)
list.first([])                       // Error(Nil)
```

`list.first` returns a `Result` because the list might be empty. Gleam
never hands you a value that might secretly be missing.

## Tuples

A tuple groups a fixed number of values, which may have *different* types:

```gleam
let point = #(3, 4)
let person = #("Ada", 36, True)
```

Read elements by position with `.0`, `.1`, and so on, or take the tuple
apart with a pattern:

```gleam
point.0            // 3
let #(x, y) = point
x + y              // 7
```

Tuples are handy for returning two things from a function. Once a tuple has
more than two or three elements, or you find yourself forgetting what `.2`
means, it's time for a custom record type (Chapter 5), which gives every
field a name.

## Dicts and sets, briefly

`gleam/dict` provides a dictionary (a hash map, in Python terms) and
`gleam/set` a set. Neither has literal syntax. You build them from lists:

```gleam
import gleam/dict

let ages = dict.from_list([#("Ada", 36), #("Grace", 45)])
dict.get(ages, "Ada")      // Ok(36)
dict.get(ages, "Linus")    // Error(Nil)
let older = dict.insert(ages, "Ada", 37)   // a NEW dict; `ages` is unchanged
```

Like everything else, dicts are immutable: `dict.insert` returns a new dict
and leaves the old one alone. Chapter 7 covers both modules properly.

<details class="predict">
<summary>Predict: what is the value of <code>c</code>, and of <code>a</code> afterwards?</summary>

```gleam
let a = [3, 4]
let b = [2, ..a]
let c = [1, ..b]
```

<span class="answer-label">Answer:</span> `c` is `[1, 2, 3, 4]`. `a` is still
`[3, 4]` and `b` is still `[2, 3, 4]`. All three lists share the cells for
`3` and `4` in memory, and that's only safe because none of them can ever
change.

</details>
