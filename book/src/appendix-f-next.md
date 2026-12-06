# Appendix F: Where to Go Next

You've reached the end of the book: well done. You can write idiomatic
Gleam, model problems with types, handle errors as values, and build
concurrent, supervised systems on the BEAM. Level 5 on the skill map comes
from using all that on problems you care about. Here are some directions.

## Practise

- **Rebuild something you've written in Python** in Gleam: a script, a data
  pipeline, a small web app. Translating forces you to rethink the design,
  which is the point.
- **[Exercism's Gleam track](https://exercism.org/tracks/gleam)** has over
  a hundred exercises, and volunteer mentors who review your solutions.
- **[Advent of Code](https://adventofcode.com)** puzzles are a great fit for
  Gleam's pattern matching, recursion, and collections. The community shares
  solutions every December.
- **Do the challenges** at the end of Chapters 2, 11, and 17.

## Build in the browser

Gleam compiles to JavaScript too. **[Lustre](https://hexdocs.pm/lustre/)** is
a framework for web front ends in the Elm style: your app is a model, a
`view` function, and an `update` function that handles messages. If you
enjoyed actors, Lustre will feel familiar, because an `update` function is
a message handler. Lustre can also render on the server and push updates over
websockets ("server components"), which plays to the BEAM's strengths.

## Go deeper on the BEAM

- **The official [Gleam language tour](https://tour.gleam.run)** is an
  interactive reference for every language feature.
- **[gleam_otp's documentation](https://hexdocs.pm/gleam_otp/)** covers
  actors and supervisors in more depth, including system messages and
  more supervisor options.
- **Distributed Erlang.** BEAM nodes on different machines can connect and
  send messages to each other's processes as if they were local. Look at the
  `gleam/erlang/node` module, and read the Erlang documentation on
  distribution.
- **Erlang and Elixir books.** *Learn You Some Erlang for Great Good!* (free
  online) is the classic introduction to OTP's ideas. *Designing for
  Scalability with Erlang/OTP* goes deep on supervision and architecture.
  The concepts transfer directly; only the syntax differs.

## Useful packages

| Need | Package |
|------|---------|
| Web framework | `wisp` (Chapter 17) |
| HTTP server, websockets | `mist` |
| HTTP client | `gleam_httpc` (Erlang), `gleam_fetch` (JavaScript) |
| JSON | `gleam_json` |
| PostgreSQL | `pog` |
| SQLite | `sqlight` |
| SQL query generation from `.sql` files | `squirrel` |
| Files | `simplifile` |
| Command-line apps | `argv`, `glint`, `clip` |
| Dates and times | `gleam_time` |
| Regular expressions | `gleam_regexp` |
| Property-based testing | `qcheck` |
| Snapshot testing | `birdie` |
| Front end | `lustre` |

Browse everything at [packages.gleam.run](https://packages.gleam.run).

## The community

Gleam has an unusually friendly community. The Gleam Discord server, linked
from [gleam.run](https://gleam.run), is the place to ask questions, including
beginner ones, and the same site links to the newsletter, blog, and
conference talks. When you build something, share
it. That's how the ecosystem grows.

## One last review

Open the [skill map](skill-map.md). Be honest. For every skill below 4,
reread the chapter, redo its exercises from a blank file, and then build one
small thing that uses it. Then come back in a month and do the reviews at
the end of each chapter again, without looking. If you can still answer them,
it's yours.

Happy hacking, and welcome to the BEAM.
