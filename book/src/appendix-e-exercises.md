# Appendix E: The `gleamings` Exercises

Every chapter from 0 to 17 (except Chapter 1) has a set of exercises: 116
in all. They live in the `exercises/` folder, a normal Gleam project that is
**your workspace**.

## How it works

Each exercise is a function in `exercises/src/chNN_topic.gleam` whose body
is a `todo` with a hint:

```gleam
/// Exercise 6.3
/// The last element of a list, or Error(Nil) if it is empty.
///
pub fn last(list: List(a)) -> Result(a, Nil) {
  todo as "6.3: patterns [], [x], and [_, ..rest]"
}
```

The matching tests are in `exercises/test/chNN_topic_test.gleam`. Replace
the `todo` with code that makes the tests pass. The tests are the precise
specification, so read them whenever the description leaves you unsure.

## Commands

Run these from the repository root:

| Command | Does |
|---------|------|
| `./gleamings` | progress for every chapter, then details of your next failing exercise |
| `./gleamings 6` | every exercise in chapter 6, passing or failing |
| `./gleamings list` | just the progress bars |
| `./gleamings watch` | re-check automatically every time you save |
| `./gleamings reset 6` | replace your chapter 6 file with fresh stubs (asks first) |
| `./gleamings book` | open this book in your browser |

A failing exercise shows *why* it failed:

```text
✗ 3.5 clock   (src/ch03_values.gleam)
    a check failed (test line 27)
        code: assert ex.clock(3725) == "1:02:05"
        left: "1:2:5"
       right: "1:02:05"
```

`left` is what your code returned, and `right` is what the test expected.

Every test has a five-second limit, so a process waiting for a message
that never comes (Chapters 13–16) shows up as a timeout instead of hanging.

## Working on exercises

- **Do them after reading the chapter**, not before. They practise what the
  chapter taught, and the hints refer to it.
- **Try without the hint first.** The hint is in the `todo` message so you
  see it in the runner. Cover it with your hand if you like a challenge.
- **Make one exercise pass at a time.** Exercises in a chapter sometimes
  build on each other. If exercise 13.6 fails with exercise 13.5's message,
  that's why.
- **Don't edit the tests.** They're the spec. (The runner copies them fresh
  from `solutions/` whenever exercises are regenerated, so edits wouldn't
  survive anyway.) Write *extra* tests in your own `_test.gleam` files, and
  run them with `gleam test` inside `exercises/`.
- **Compiler errors come first.** If your code doesn't compile, the runner
  shows the compiler's message instead of test results. Read it (Appendix C).

## Solutions

Reference solutions are in `solutions/src/`, inside the `// SOLUTION` blocks
that the stubs were generated from. Look only after you've solved an
exercise or been stuck for a good while. Comparing your solution with
another is one of the best ways to learn idioms, and there's always more than
one good answer.

## For the curious: how the runner works

The runner is ordinary Gleam: `exercises/test/gleamings.gleam` plus a little
Erlang in `gleamings_ffi.erl`. It finds every test module named `chNN_*_test`,
runs each `exNN_*_test` function in its own process with a timeout (Chapter
13), and turns Gleam's crash reports into the friendly messages above. Read
it after Chapter 13. You'll understand all of it.

The stubs are generated from the solutions by `tools/sync_exercises.py`, and
`tools/verify.sh` checks that every solution passes its tests and every
stub compiles.
