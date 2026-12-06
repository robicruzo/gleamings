# Data Wrangling: Pipelines over Collections

If you've used the Tidyverse, you already think functionally about data. You
just haven't been calling it that. `filter`, `mutate`, `arrange`,
`group_by`, and `summarise` take a table and return a *new* table. You chain
them with a pipe. Nothing is modified in place. That's exactly the style of
this chapter, with one difference: instead of verbs that know about data
frames, Gleam gives you general-purpose functions over lists, dicts, and
sets, and you supply small functions that say what you mean.

We'll analyse a small running log. Everything here is in
`listings/ch07/wrangling`.

## The data

<span class="filename">Filename: src/runs.gleam</span>

```gleam
{{#include ../../listings/ch07/wrangling/src/runs.gleam:data}}
```

<span class="caption">Listing 7-1: A list of records is a table with typed columns</span>

A `List(Run)` is a data frame where every row is guaranteed to have all five
columns with the right types. `terrain` isn't a string that might be
`"trial"` by mistake: it's a custom type with exactly three values.

Derived values are just functions:

```gleam
{{#include ../../listings/ch07/wrangling/src/runs.gleam:pace}}
```

<span class="caption">Listing 7-2: A derived "column"</span>

## filter and map

```gleam
{{#include ../../listings/ch07/wrangling/src/runs.gleam:filter_map}}
```

<span class="caption">Listing 7-3: `filter` keeps rows; `map` transforms them</span>

In dplyr: `log |> filter(distance_km >= 10) |> mutate(label = ...) |> pull(label)`.

`list.filter` keeps the elements for which the function returns `True`.
`list.map` transforms every element. Both return new lists. Other
"selecting" functions you'll use: `list.take`, `list.drop`, `list.find`
(the first match, as a `Result`), `list.partition` (split into matching and
non-matching), and `list.filter_map` (filter and transform in one go, using
`Result`).

## Sorting

`list.sort` takes a comparison function that returns an `Order` (`Lt`,
`Eq`, or `Gt`). Each type's module provides one: `int.compare`,
`float.compare`, `string.compare`.

```gleam
{{#include ../../listings/ch07/wrangling/src/runs.gleam:sort}}
```

<span class="caption">Listing 7-4: Sorting by a derived value, and by two keys</span>

Two tricks to remember:

- **Descending order**: swap the arguments, `float.compare(b.x, a.x)`. (Or
  wrap the comparator with `order.reverse`.)
- **Several keys**: compare by the first key, then
  `order.break_tie(second_comparison)`, which is used only when the first
  comparison was `Eq`. This is `arrange(runner, desc(distance_km))`.

The sort is stable, so equal elements keep their original order.

## Grouping and summarising

This is `group_by() |> summarise()`:

```gleam
{{#include ../../listings/ch07/wrangling/src/runs.gleam:group}}
```

<span class="caption">Listing 7-5: Total distance per runner</span>

`list.group` returns a `Dict(String, List(Run))`, mapping each key to the rows
with that key. `dict.map_values` then summarises each group.

<div class="box">

**Dicts have no order.** When you turn a dict into a list with
`dict.to_list`, the order of the pairs is unspecified. Unlike Python 3.7+
dicts, they don't remember insertion order. Always sort before you display
or compare results.

</div>

Counting is so common that it's worth seeing the fold-based version, which
avoids building the intermediate lists:

```gleam
{{#include ../../listings/ch07/wrangling/src/runs.gleam:count}}
```

<span class="caption">Listing 7-6: Counting with `fold` and `dict.upsert`</span>

`dict.upsert` ("update or insert") calls your function with `Some(current)`
if the key exists, or `None` if it doesn't, and stores whatever you return.
`Option` (with its `Some` and `None` variants) is the standard library's type
for "a value that might be missing". Chapter 8 compares it with `Result`.

And a "top N" is just a pipeline:

```gleam
{{#include ../../listings/ch07/wrangling/src/runs.gleam:top}}
```

<span class="caption">Listing 7-7: A leaderboard</span>

## Sets

`gleam/set` gives you unordered collections of unique values, with the usual
operations: `union`, `intersection`, `difference`, `contains`.

```gleam
{{#include ../../listings/ch07/wrangling/src/runs.gleam:sets}}
```

<span class="caption">Listing 7-8: Who runs on both road and trail?</span>

If you only need to remove duplicates from a list, `list.unique` does it
and keeps the first occurrence of each element in order.

## Joins

A join is a lookup in a dict built from the other table:

```gleam
{{#include ../../listings/ch07/wrangling/src/runs.gleam:join}}
```

<span class="caption">Listing 7-9: A left join, then a group-and-sum</span>

`dict.get` returns a `Result`, because the key might be missing. `dev`
isn't in any club. We convert it to an `Option` and use `option.unwrap` to
fill in a default, so this is a *left* join: unmatched rows are kept with
"Unattached". For an inner join, you'd use `list.filter_map` and drop the
rows that don't match.

## Putting it on screen

```gleam
{{#include ../../listings/ch07/wrangling/src/runs.gleam:report}}
```

<span class="caption">Listing 7-10: A plain-text report</span>

```text
{{#include ../../listings/ch07/wrangling/output.txt}}
```

## The phrasebook

| dplyr / purrr | Gleam |
|---------------|-------|
| `filter(df, cond)` | `list.filter(rows, fn(r) { cond })` |
| `mutate` / `transmute` | `list.map(rows, fn(r) { Row(..r, new: ...) })` |
| `select(df, a, b)` | `list.map(rows, fn(r) { #(r.a, r.b) })` |
| `arrange(df, x, desc(y))` | `list.sort(rows, fn(a, b) { compare(a.x, b.x) \|> order.break_tie(compare(b.y, a.y)) })` |
| `group_by(k) \|> summarise(...)` | `list.group(rows, by: key) \|> dict.map_values(summarise)` |
| `count(df, k)` | fold with `dict.upsert` |
| `distinct(df, k)` | `list.map(rows, key) \|> list.unique` |
| `slice_head(n = 3)` | `list.take(rows, 3)` |
| `left_join(x, y, by = "k")` | build a `dict` from `y`, `dict.get` while mapping `x` |
| `purrr::reduce` | `list.fold` |
| `purrr::map2` | `list.map2` |
| `tidyr::nest` | `list.group` |
| `any()` / `all()` | `list.any` / `list.all` |

What you lose compared to R: no vectorised arithmetic, and no columnar
storage for millions of rows. What you gain: every column name and type is
checked before the program runs, missing values are explicit (`Option`), and
the same pipeline style works for *any* data, not just tables.

## Summary

- Lists of records are typed tables; derived columns are functions.
- `filter`, `map`, `sort`, `take`, `partition`, `find` select and reshape.
- `list.sort` takes an `Order`-returning comparator; use `order.break_tie`
  for several keys and swapped arguments for descending order.
- `list.group` + `dict.map_values` is group-and-summarise; `fold` with
  `dict.upsert` counts.
- Sets handle uniqueness and membership; joins are dict lookups.
- Dicts are unordered: sort before displaying or comparing.

## Exercises

```console
$ ./gleamings 7
```

Ten exercises: revenue totals, distinct products, revenue by region, the
biggest sale, word counts, top words with tie-breaking, multi-key sorting,
grouping anagrams (a LeetCode classic), set intersection, and partitioning.

## Rate yourself

<div class="skill-check" data-skill="collections"></div>

## Review

<details class="predict">
<summary>From Chapter 6: why do accumulator-based list functions usually end with <code>list.reverse</code>?</summary>

Because you can only add to the front of a list cheaply, so walking a list
and prepending each result builds the output backwards. One reverse at the
end fixes the order in a single pass.

</details>

<details class="predict">
<summary>From Chapter 6: what makes a call a tail call, and why does it matter?</summary>

The recursive call is the very last thing the function does, with nothing
left to compute after it returns. The BEAM turns tail calls into jumps, so
the recursion runs in constant memory, like a loop.

</details>

<details class="predict">
<summary>From Chapter 5: what's wrong with modelling a loading screen as <code>is_loading: Bool, data: Option(a), error: Option(e)</code>?</summary>

It allows impossible combinations, such as loading *and* failed *and* holding
data. A custom type with one variant per state (`NotAsked`, `Loading`,
`Loaded(data)`, `Failed(error)`) makes those states impossible to construct.

</details>
