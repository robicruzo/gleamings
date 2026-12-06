# Gleamings

**Functional programming on the BEAM, one project at a time.**

A book that teaches [Gleam](https://gleam.run), functional programming, and
the Erlang VM to people who already know how to program (probably in Python,
maybe with some R). It's modelled on what makes *The Rust Programming
Language* work: a fast "chapter 0" for the basics, a real project in the
second chapter, one chapter per idea that changes how you think, and
projects that pull everything together. Along the way you write 116
Rustlings-style exercises, checked by one command.

| Part | You build |
|------|-----------|
| Chapter 2 | a guessing game |
| Chapters 3–10 | immutability, functions, custom types, recursion, collections, errors, modules, testing |
| Chapter 11 | `tally`, a CLI that parses messy CSV and reports on it |
| Chapters 13–16 | processes, actors, supervisors, concurrency patterns |
| Chapter 17 | `linkly`, a concurrent JSON web service with crash-proof state and per-client rate limiting |

## Quick start

You need Gleam (1.19+), Erlang/OTP (27+), and, to read the book offline,
[mdbook](https://rust-lang.github.io/mdBook/).

```sh
brew install gleam erlang rebar3 mdbook   # or see Chapter 1 for other systems

./gleamings book    # open the book in your browser, offline
./gleamings         # see your exercise progress and what's next
./gleamings watch   # re-check exercises every time you save
```

Tip: add this folder to your `PATH` (or alias `gleamings`) and
`gleamings book` works from anywhere, like `rustup doc --book`.

## What's in here

```text
book/        the book (mdbook sources; builds to book/build/)
listings/    every code listing, as real Gleam projects
exercises/   your workspace: replace each `todo` and run ./gleamings
solutions/   reference solutions (the exercises are generated from these)
tools/       verify.sh, sync_exercises.py, new_listing.sh
gleamings    the command you run
```

## Keeping the book honest

```sh
./gleamings verify
```

compiles every listing, checks formatting and warnings, runs every listing's
tests, confirms that deliberately broken listings *don't* compile (and saves
their real error messages for the book), runs each program whose output the
book shows, runs all 116 reference solutions against the exercise tests,
checks that the exercise stubs compile, and builds the book.

## Publishing to GitHub Pages

`.github/workflows/pages.yml` builds the book and deploys it to GitHub Pages
on every push to `main`. Enable Pages in the repository settings with
"GitHub Actions" as the source.
