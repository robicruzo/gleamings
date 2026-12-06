# Errors Are Values

In Python, a function that fails *raises an exception*. The exception flies
up the call stack, skipping every line in between, until something catches
it, or nothing does and the program dies. Looking at a function's signature,
you can't tell what it might raise. `int("x")` raises `ValueError`,
`d["k"]` raises `KeyError`, `open(path)` raises half a dozen things, and
you find out which ones the first time they happen.

Gleam has no exceptions. **A function that can fail returns a value that
says whether it succeeded**, and its type says so. You've been doing this
since Chapter 2 with `int.parse` and `input.input`. This chapter makes it
systematic:

- [`Result` and `Option`](ch08-01-result-and-option.md): the two types for
  "this might not work" and "this might not be there";
- [`use`: Flattening the Pyramid](ch08-02-use.md): the one piece of syntax
  that makes chains of fallible steps read like straight-line code;
- [To Crash or Not to Crash](ch08-03-to-crash-or-not.md): when `let assert`
  and `panic` are the *right* answer, and how that connects to the BEAM's
  famous "let it crash" philosophy.

All of the code is in `listings/ch08/errors`.
