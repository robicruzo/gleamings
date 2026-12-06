# Introduction

## Who this book is for

You can already program. You know what a variable, a loop, a function, and a
dictionary are. You can solve a LeetCode "medium" if you're given some time.
You are probably most at home in Python, and you may have written some R with
the Tidyverse. What you don't have yet is:

- a feel for **functional programming**, beyond "I've used `map` once";
- experience with a **statically typed** language whose compiler you trust;
- any idea how the **BEAM** works, or why people who use it love it so much.

By the end of this book you will be able to:

- read and write idiomatic Gleam without looking things up every few lines;
- model a problem with custom types so that whole categories of bugs can't
  happen;
- process data with pipelines of small, pure, tested functions;
- handle errors as ordinary values, without exceptions and without `try`
  pyramids;
- build concurrent programs out of processes and actors, and arrange them
  under supervisors so they heal themselves when something crashes;
- ship a JSON web service with state that survives crashes, and test it.

## How this book is organised

The book alternates between **concept chapters** and **project chapters**.
Concept chapters teach one idea in depth. Project chapters throw you into a
realistic program and use the ideas together, *including some you haven't
formally met yet*. That's on purpose: seeing an idea used for real first makes
the later explanation stick.

| Part | Chapters | What happens |
|------|----------|--------------|
| Chapter 0 | 0 | A fast tour of the basics: numbers, strings, lists, functions, `case`, pipes. Skim it if you like; come back when you need it. |
| Getting started | 1–2 | Install Gleam, meet the tooling, and build a **guessing game**. |
| Thinking in functions | 3–10 | The core of the language and of functional programming: immutability, functions as values, custom types, recursion, collections, errors, modules, and testing. |
| Project | 11–12 | **`tally`**, a command-line tool that parses messy CSV and reports on it; then strings and binary data. |
| The BEAM | 13–16 | Processes, actors, supervisors, and concurrency patterns. This is where Gleam shines. |
| Final project | 17 | A **concurrent web service** with JSON, crash-proof state, and an actor per client for rate limiting. |

The appendices hold a "Gleam by Example" cheat sheet, a Python/R-to-Gleam
phrasebook, a guide to reading compiler errors, and notes on calling Erlang
and JavaScript.

## How to read a chapter

Reading a programming book is not the same as learning from one. Every chapter
is built around a loop that is designed to make ideas stick:

1. **Read** the explanation and the listings.
2. **Predict.** Boxes marked 🤔 ask what a piece of code does *before* showing
   you. Actually commit to an answer, out loud or on paper, before you open
   the box. Being wrong and finding out why is the fastest way to learn
   there is.
3. **Type it.** Don't copy and paste the listings. Type them, run them, break
   them on purpose, and read what the compiler says.
4. **Practise.** Each chapter ends with exercises in the `exercises/` folder.
   Run `./gleamings` to see what's next, fix it, and run it again.
5. **Rate yourself** honestly on the [skill map](skill-map.md).
6. **Review.** The end of each chapter also asks a few questions about
   *earlier* chapters. That's spaced repetition: recalling something just as
   you're about to forget it is what moves it into long-term memory.

## Conventions

Code listings that belong to a project have a caption and a file name:

<span class="filename">Filename: src/hello.gleam</span>

```gleam
import gleam/io

pub fn main() -> Nil {
  io.println("Hello!")
}
```

<span class="caption">Listing 0-1: A listing with a caption</span>

Some code is shown precisely *because* it is wrong. It is marked like this:

```gleam,does_not_compile
let x: Int = "five"
```

```gleam,panics
let assert Ok(n) = int.parse("five")
```

```gleam,not_idiomatic
let total = list.fold(numbers, 0, fn(acc, n) { acc + n })
```

The first doesn't compile, the second compiles but crashes when it runs, and
the third works but isn't how experienced Gleam programmers would write it
(they would write `int.sum(numbers)`).

Terminal sessions start with `$`. Type what comes after the `$`; the other
lines are what the computer prints back:

```console
$ gleam --version
gleam 1.19.2
```

Boxes like this one hold side notes, tips, and comparisons with Python or R:

<div class="box">

**Coming from Python.** A box like this compares a Gleam idea to the Python
(or R) you already know. Skip it if it doesn't help you.

</div>

## The source code

Every listing in this book lives in the `listings/` folder of the repository
as a real Gleam project, and the book includes the code straight from those
files. The `tools/verify.sh` script compiles every listing, runs its tests,
checks that the deliberately broken listings really *don't* compile, and
captures their error messages, so the errors you see in the book are the ones
your compiler will print.

If something in the book doesn't work for you, check `gleam --version`
first. The language is stable, but libraries evolve.

## Reading offline

From the repository root:

```console
$ ./gleamings book
```

builds the book (if needed) and opens it in your browser, no internet
required. `./gleamings serve` does the same with live reload, handy if you
start writing notes in the margins.
