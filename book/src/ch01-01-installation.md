# Installation

Gleam needs two things: the `gleam` binary itself, and the Erlang runtime
(the BEAM) to run what it compiles. `rebar3`, Erlang's build tool, is also
worth installing because a few packages need it.

The official [install page](https://gleam.run/install) has step-by-step
instructions for every operating system and package manager. The short
versions are below.

## macOS

With [Homebrew](https://brew.sh):

```console
$ brew install gleam erlang rebar3
```

## Linux

Most distributions package Erlang (`erlang` or `erlang-nox`). For Gleam
itself, download the prebuilt binary for your platform from the
[releases page](https://github.com/gleam-lang/gleam/releases), unpack it, and
put `gleam` somewhere on your `PATH`. Homebrew, `asdf`, `mise`, Nix, Snap
(on Ubuntu), and the Arch, Alpine, Gentoo, openSUSE, and Void repositories
also carry Gleam.

## Windows

With [Scoop](https://scoop.sh):

```console
$ scoop install gleam erlang rebar3
```

`winget` and `mise` work too.

## Check that it worked

```console
$ gleam --version
gleam 1.19.2
$ erl -noshell -eval 'io:format("~s~n", [erlang:system_info(otp_release)]), halt().'
29
```

Any Gleam 1.x from 1.19 onwards and Erlang/OTP 27 or newer will work with
this book. If your versions are older, upgrade before you go on: Gleam is
young and moves quickly, and a few features used here (such as `assert` in
tests and the `echo` keyword) aren't in old releases.

## Set up your editor

Gleam ships with a **language server** built into the `gleam` binary, so any
editor that speaks the Language Server Protocol gets the full experience:
errors as you type, type information on hover, go to definition, rename,
autocomplete, formatting on save, and *code actions* that write code for you.

- **VS Code**: install the official "Gleam" extension. If it can't start
  the language server, make sure `gleam` is on VS Code's `PATH`.
- **Zed**: open a `.gleam` file and accept the prompt to install the Gleam
  extension.
- **Neovim**: `nvim-lspconfig` includes a `gleam` configuration. On Neovim
  0.11+, add `vim.lsp.enable('gleam')` to your `init.lua`.
- **Helix**: works out of the box once `gleam` is on your `PATH`.
- **Anything else**: Emacs, JetBrains IDEs, Sublime Text, Vim, and Kakoune
  all have instructions on the [install page](https://gleam.run/install).
  Any editor with a Language Server Protocol client can run `gleam lsp`.

Turn on **format on save**. Gleam has exactly one code style, enforced by
`gleam format`, and you'll never think about indentation again.

## Get the book's code

If you haven't already, clone this book's repository. Everything lives
there:

```text
gleamings/
├── book/          the book you're reading (mdbook sources)
├── listings/      every code listing, as real Gleam projects
├── exercises/     YOUR workspace: exercises to complete
├── solutions/     reference solutions (try not to peek)
├── tools/         scripts that keep the book honest
└── gleamings      the command you'll run constantly
```

Try it now:

```console
$ ./gleamings
```

You'll see a progress report with every exercise failing, and the first one
waiting for you. That's exactly right: you haven't written anything yet.

<div class="box">

**Reading the book offline.** `./gleamings book` builds this book and opens
it in your browser. You'll need [mdbook](https://rust-lang.github.io/mdBook/)
for that (`brew install mdbook` or `cargo install mdbook`). If you put the
repository folder on your `PATH`, `gleamings book` works from anywhere, just
like `rustup doc --book`.

</div>
