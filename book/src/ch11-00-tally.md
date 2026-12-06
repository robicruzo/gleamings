# Project: `tally`, a Command-Line Data Cruncher

Time to build something you'd actually use. `tally` reads a CSV export of
bank transactions, the kind every bank and budgeting app produces, and
answers questions about it:

```console
$ gleam run -- summary data/transactions.csv
```

```text
{{#include ../../listings/ch11/tally/output-summary.txt}}
```

Look at the first three lines. Real data is messy. This file has a row with
no category, a date that doesn't exist (February 31st), and an amount
someone typed as "twelve". A naive script would crash on the first bad row,
or worse, silently treat "twelve" as zero. `tally` reports each problem
with its line number, skips those rows, and still answers the question.

This project pulls together everything from Chapters 3–10: custom types,
pattern matching, recursion, collection pipelines, `Result` and `use`,
opaque-ish modules, and tests. It also adds the last ingredients for real
tools: reading files, reading command-line arguments, and exit codes.

## Design first: the types

Before writing any logic, decide what the data *is*. Here's the heart of
the program:

<span class="filename">Filename: src/tally/transaction.gleam</span>

```gleam
{{#include ../../listings/ch11/tally/src/tally/transaction.gleam:types}}
```

<span class="caption">Listing 11-1: The domain types</span>

Three design decisions are already visible:

1. **Money is an `Int` of cents, not a `Float`.** Floats can't represent
   0.10 exactly, and summing thousands of them drifts. Every financial system
   stores integer minor units. `-4.50` becomes `-450`.
2. **Dates are a validated type**, not strings. A `Transaction` can't
   contain February 31st, because `date.parse` refuses to make one.
3. **Every way a row can be bad is a variant of `Problem`.** Error messages
   are generated from these values in one place, at the edge, as in
   Chapter 8.

## The plan

The program is organised as a **functional core** (pure modules that turn
text into values and values into text) and a thin **imperative shell** that
does the I/O:

```text
src/
├── tally.gleam              the shell: arguments, files, printing, exit codes
└── tally/
    ├── cli.gleam            arguments → Command
    ├── csv.gleam            a line of text → fields
    ├── money.gleam          "−4.50" ↔ −450
    ├── date.gleam           "2026-01-31" → Date
    ├── transaction.gleam    fields → Transaction, file → (good rows, errors)
    └── report.gleam         transactions → summaries → text
```

Everything except `tally.gleam` is pure, so it can all be tested without
touching the file system. The next three sections build it bottom-up:

- [Parsing Without Fear](ch11-01-parsing.md): money, dates, CSV, rows
- [Aggregating and Reporting](ch11-02-aggregating.md): summaries and tables
- [The Imperative Shell](ch11-03-shell.md): arguments, files, and exit codes

The complete project is in `listings/ch11/tally`. Set up your own with:

```console
$ gleam new tally
$ cd tally
$ gleam add argv simplifile
```
