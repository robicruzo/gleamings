# Appendix B: Python and R to Gleam

A phrasebook for translating habits. "Python" means idiomatic modern Python;
"R" means the Tidyverse.

## Basics

| Python | Gleam |
|--------|-------|
| `x = 5` then `x = x + 1` | `let x = 5` then `let x = x + 1` (a new binding, not mutation) |
| `None` | no direct equivalent: use `Option(a)` (`Some`/`None`) or `Result` |
| `f"Hi {name}, you are {age}"` | `"Hi " <> name <> ", you are " <> int.to_string(age)` |
| `str(42)`, `int("42")` | `int.to_string(42)`, `int.parse("42")` (returns a `Result`) |
| `len(xs)` | `list.length(xs)`, `string.length(s)`, `dict.size(d)` |
| `xs[0]` | `list.first(xs)` (a `Result`), or pattern match `[first, ..]` |
| `xs.append(x)` | `[x, ..xs]` (prepend, fast) or `list.append(xs, [x])` (slow) |
| `d["k"]` | `dict.get(d, "k")` (a `Result`) |
| `d["k"] = v` | `let d = dict.insert(d, "k", v)` (a new dict) |
| `if/elif/else` | `case` with patterns and guards |
| `x if cond else y` | `case cond { True -> x  False -> y }` or `bool.guard` |
| `for x in xs:` | `list.each`, `list.map`, `list.fold`, or recursion |
| `while cond:` | a recursive function |
| `[f(x) for x in xs if p(x)]` | `xs \|> list.filter(p) \|> list.map(f)` |
| `{k: v for k, v in pairs}` | `dict.from_list(pairs)` |
| `sorted(xs, key=lambda x: x.age)` | `list.sort(xs, fn(a, b) { int.compare(a.age, b.age) })` |
| `sum(xs)`, `max(xs)` | `int.sum(xs)`, `list.max(xs, int.compare)` |
| `zip(a, b)`, `enumerate(xs)` | `list.zip(a, b)`, `list.index_map(xs, fn(x, i) { ... })` |
| `lambda x: x * 2` | `fn(x) { x * 2 }` |
| `functools.partial(f, 10)` | `f(10, _)` |
| `functools.reduce(f, xs, init)` | `list.fold(xs, init, f)` |

## Types and classes

| Python | Gleam |
|--------|-------|
| `@dataclass class User: name: str; age: int` | `pub type User { User(name: String, age: Int) }` |
| `dataclasses.replace(u, age=37)` | `User(..u, age: 37)` |
| `class Shape` + subclasses | `pub type Shape { Circle(..) Square(..) }` |
| `isinstance(s, Circle)` | `case s { Circle(..) -> ... }` |
| `enum.Enum` | a custom type with no fields: `type Color { Red Green Blue }` |
| methods: `user.greet()` | functions: `user.greet(user)` or `user \|> user.greet` |
| `__eq__` | automatic structural equality with `==` |
| abstract base class / protocol | pass functions, or a record of functions |
| private by convention (`_name`) | private by default; `pub` to export |
| `typing.Generic[T]` | type parameters: `type Box(a) { Box(a) }` |

## Errors

| Python | Gleam |
|--------|-------|
| `raise ValueError("bad")` | `Error(BadValue)` returned as a value |
| `try: ... except ValueError: ...` | `case result { Ok(x) -> ... Error(e) -> ... }` |
| a chain of calls that might raise | `use x <- result.try(step())` lines |
| `assert x > 0` | `let assert` / `panic` for bugs; `Result` for expected failures |
| an exception hierarchy | an error custom type with one variant per failure |

## Concurrency

| Python | Gleam (on the BEAM) |
|--------|---------------------|
| `threading.Thread(target=f).start()` | `process.spawn(f)` |
| `queue.Queue` between threads | a `Subject` |
| `asyncio.gather(*tasks)` | spawn processes, collect replies (Chapter 16) |
| `asyncio.wait_for(task, timeout)` | `process.receive(subject, within: ms)` |
| `threading.Lock` around shared state | an actor that owns the state |
| `concurrent.futures.ThreadPoolExecutor` | a worker pool of processes |
| a process manager (systemd, supervisord) | OTP supervisors, inside your program |

## Tidyverse

| R | Gleam |
|---|-------|
| `df \|> filter(x > 3)` | `rows \|> list.filter(fn(r) { r.x > 3 })` |
| `df \|> mutate(y = x * 2)` | `rows \|> list.map(fn(r) { Row(..r, y: r.x * 2) })` |
| `df \|> select(a, b)` | `rows \|> list.map(fn(r) { #(r.a, r.b) })` |
| `df \|> arrange(desc(x))` | `rows \|> list.sort(fn(a, b) { int.compare(b.x, a.x) })` |
| `df \|> group_by(k) \|> summarise(n = n())` | `rows \|> list.group(fn(r) { r.k }) \|> dict.map_values(fn(_, rs) { list.length(rs) })` |
| `df \|> count(k)` | fold with `dict.upsert` |
| `df \|> distinct(k)` | `rows \|> list.map(fn(r) { r.k }) \|> list.unique` |
| `df \|> slice_head(n = 5)` | `list.take(rows, 5)` |
| `left_join(a, b, by = "k")` | build a `dict` from `b`, look up while mapping `a` |
| `purrr::map(xs, f)` | `list.map(xs, f)` |
| `purrr::map2(xs, ys, f)` | `list.map2(xs, ys, f)` |
| `purrr::reduce(xs, f)` | `list.reduce(xs, f)` / `list.fold(xs, init, f)` |
| `purrr::keep(xs, p)` / `discard` | `list.filter(xs, p)` / `list.filter(xs, fn(x) { !p(x) })` |
| `purrr::possibly(f, otherwise = NA)` | return a `Result`, then `result.unwrap(r, default)` |
| `NA` | `Option(a)` |
| `tidyr::pivot_longer` | `list.flat_map` |
| `%>%` / `\|>` | `\|>` (the same idea!) |
