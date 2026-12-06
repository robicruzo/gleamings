# Hello, BEAM!

## Creating a project

Every Gleam program lives in a project. Make one:

```console
$ gleam new hello_beam
Your Gleam project hello_beam has been successfully created.
The project can be compiled and tested by running these commands:

	cd hello_beam
	gleam test
```

Here's what you get (ignoring the `.git` folder `gleam new` also creates):

```text
hello_beam/
├── .github/workflows/test.yml   CI that runs your tests on GitHub
├── .gitignore
├── README.md
├── gleam.toml                   project name, version, dependencies
├── src/
│   └── hello_beam.gleam         your code
└── test/
    └── hello_beam_test.gleam    your tests
```

Project names use `snake_case`, and every file in `src/` is a **module**
whose name is its path: `src/hello_beam.gleam` is the module `hello_beam`,
and `src/hello_beam/parser.gleam` would be `hello_beam/parser`.

Open `src/hello_beam.gleam`:

<span class="filename">Filename: src/hello_beam.gleam</span>

```gleam
{{#include ../../listings/ch01/hello_beam/src/hello_beam.gleam}}
```

<span class="caption">Listing 1-1: The program `gleam new` generates</span>

Line by line:

- `import gleam/io` makes the standard library's `io` module available. The
  standard library (`gleam_stdlib`) is an ordinary package, listed in
  `gleam.toml` like any other dependency.
- `pub fn main() -> Nil` declares a public function called `main` that takes
  no arguments and returns `Nil`. `gleam run` looks for a public `main` in the
  module named after your project.
- `io.println(...)` prints a line. It returns `Nil`, which, as the last
  expression in the body, is what `main` returns.

## Running it

```console
$ cd hello_beam
$ gleam run
  Resolving versions
Downloading packages
 Downloaded 2 packages in 0.02s
      Added gleam_stdlib v1.3.0
      Added gleeunit v1.11.0
  Compiling gleam_stdlib
  Compiling gleeunit
  Compiling hello_beam
   Compiled in 0.25s
    Running hello_beam.main
Hello from hello_beam!
```

The first run downloads dependencies and compiles them. After that only the
code you change is recompiled, and a run takes a fraction of a second.

What actually happened? The Gleam compiler translated your module into
**Erlang**, compiled that to BEAM bytecode (look in
`build/dev/erlang/hello_beam/ebin/` for `.beam` files), started an Erlang
virtual machine, and called `hello_beam:main()`. Your Gleam program is an
Erlang program. That's why it can use everything the Erlang ecosystem has
built over nearly 40 years, and why Chapter 13 is so exciting.

<div class="box">

**Gleam also compiles to JavaScript.** `gleam run --target javascript` runs
the same program on Node.js (or Deno or Bun). That's how frameworks like
Lustre build browser apps in Gleam. This book sticks to the Erlang target,
because processes, actors, and supervisors are BEAM features.

</div>

## Running the tests

`gleam new` also created a test:

<span class="filename">Filename: test/hello_beam_test.gleam</span>

```gleam
{{#include ../../listings/ch01/hello_beam/test/hello_beam_test.gleam}}
```

<span class="caption">Listing 1-2: The generated test module</span>

```console
$ gleam test
   Compiled in 0.13s
    Running hello_beam_test.main
.
1 passed, no failures
```

The test runner, **gleeunit**, finds every public function whose name ends in
`_test` in every module under `test/` whose name ends in `_test`, and runs
it. A test passes if it returns normally and fails if it crashes. The
`assert` keyword crashes when its expression is `False`, and when it does it
prints both sides of the comparison:

```text
assert test/hello_beam_test.gleam:12
 test: hello_beam_test.hello_world_test
 code: assert greeting == "Hello, Mike!"
 left: "Hello, Joe!"
right: "Hello, Mike!"
 info: Assertion failed.
```

That's all there is to the testing framework. You'll write a lot of tests in
this book, starting in the next chapter.

## The rest of the toolbox

| Command | What it does |
|---------|--------------|
| `gleam run` | compile and run `main` in the project's main module |
| `gleam run -m some/module` | run `main` in a different module (great for scratch files) |
| `gleam test` | compile and run all tests |
| `gleam check` | type-check without producing code (fast) |
| `gleam format` | format every file; `--check` to just verify |
| `gleam add pkg` | add a dependency from [Hex](https://hex.pm), the BEAM package registry |
| `gleam remove pkg` | remove one |
| `gleam docs build` | generate HTML docs from your `///` comments |
| `gleam shell` | open an Erlang shell with your project loaded |
| `gleam export erlang-shipment` | package your app to deploy on a server |

<div class="box">

**There is no Gleam REPL.** Python people miss this at first. The Gleam way
is a scratch module: create `src/scratch.gleam` with a `main` function, put
whatever you want to try in it, sprinkle in `echo`, and run
`gleam run -m scratch`. With the language server checking types as you type,
it's a surprisingly pleasant loop.

</div>
