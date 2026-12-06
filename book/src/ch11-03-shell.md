# The Imperative Shell

Everything so far is pure. Now for the part that touches the outside
world: command-line arguments, files, standard output and error, and the
process exit code.

## Commands are data too

Before doing anything, turn the raw argument list into a value that says
what the user asked for:

<span class="filename">Filename: src/tally/cli.gleam</span>

```gleam
{{#include ../../listings/ch11/tally/src/tally/cli.gleam:cli}}
```

<span class="caption">Listing 11-15: Parsing arguments into a `Command`</span>

Pattern matching on a list of strings *is* an argument parser, at least
for small tools. `["top", path, count]` matches exactly three arguments
starting with `"top"`. The `if n > 0` guard rejects nonsense counts.
`[] | ["help"] | ["--help"] | ["-h"]` treats several spellings as one.
(For bigger tools, the [`glint`](https://hexdocs.pm/glint/) and
[`clip`](https://hexdocs.pm/clip/) packages handle flags, subcommands, and
generated help text.)

## The shell

<span class="filename">Filename: src/tally.gleam</span>

```gleam
{{#include ../../listings/ch11/tally/src/tally.gleam:all}}
```

<span class="caption">Listing 11-16: The whole imperative shell</span>

The new pieces:

- **`argv.load().arguments`** gives the command-line arguments (the
  [`argv`](https://hexdocs.pm/argv/) package smooths over differences between
  the Erlang and JavaScript runtimes). When you run through `gleam run`, put
  your program's arguments after `--` so Gleam doesn't try to interpret them.
- **`simplifile.read`** reads a file into a `String`, returning
  `Result(String, FileError)`. [`simplifile`](https://hexdocs.pm/simplifile/)
  is the standard choice for file I/O in Gleam: reading, writing, listing
  directories, and so on.
- **`io.println_error`** writes to standard error, so warnings don't pollute
  the output if you redirect it to a file (`tally summary x.csv > report.txt`).
- **`halt`** sets the exit code. The standard library doesn't provide this,
  so we borrow it from Erlang with an `@external` declaration: "there's a
  function called `halt` in the Erlang module `erlang`, and here's its Gleam
  type." That's Gleam's **foreign function interface**, and it's
  usually this small. Appendix D has more.

And look at `execute`. It's the *pure* heart of the shell: given a command
and transactions, it returns the text to print. Everything effectful is
in `main` and `run`, and they're too simple to get wrong. `execute` is easy
to test:

<span class="filename">Filename: test/tally_test.gleam</span>

```gleam
{{#include ../../listings/ch11/tally/test/tally_test.gleam:execute_test}}
```

<span class="caption">Listing 11-17: Testing the program's behaviour without any files</span>

## Running it

Errors go to standard error, with a non-zero exit code:

```console
$ gleam run -- tops data/transactions.csv
```

```text
{{#include ../../listings/ch11/tally/output-bad.txt}}
```

```console
$ gleam run -- summary nope.csv
```

```text
{{#include ../../listings/ch11/tally/output-missing.txt}}
```

## Shipping it

`gleam run` is for development. To give `tally` to someone else, build an
**Erlang shipment**, a self-contained folder with your compiled code and
a start script:

```console
$ gleam export erlang-shipment
$ build/erlang-shipment/entrypoint.sh run summary data/transactions.csv
```

The machine running it needs Erlang installed, but not Gleam.

## What you built

About 450 lines of Gleam (comments included), every one of them either pure and tested, or too
simple to need it. Compare it with how you'd write the same tool in Python:

| Concern | Typical Python script | `tally` |
|---------|----------------------|---------|
| Bad amount | `float("twelve")` raises; script dies | `BadAmount("twelve")`, reported with line number |
| Money arithmetic | floats, rounding drift | integer cents |
| Feb 31st | accepted as a string, or crashes in `strptime` | rejected by `date.parse` |
| Quoted commas | `line.split(",")` gets it wrong | state-machine parser, tested |
| Testing | needs temp files, or mocking `open` | `execute` is pure |
| A new command | edit an `if/elif` chain, hope | add a `Command` variant; the compiler lists every place to update |

## Challenges

1. Add a `--sort name|amount` option to `month`.
2. Add a `categories` command that lists each category with its number of
   transactions.
3. Make `tally` exit with code 2 when there were any bad rows, so a script
   can notice. (Where does that decision belong: core or shell?)
4. Support a `budget.csv` of monthly limits per category and flag the
   categories that went over. You'll want a join (Chapter 7).

## Exercises

```console
$ ./gleamings 11
```

Five exercises in the same spirit: parsing `key = value` settings, a whole
config file with line-numbered errors (using `list.try_fold`), averages by
category, a command-line option parser with flags in any order, and an
aligned table formatter.

## Rate yourself

<div class="skill-check" data-skill="io"></div>
<div class="skill-check" data-skill="errors"></div>

## Review

<details class="predict">
<summary>From Chapter 10: what is a round-trip property, and where did <code>tally</code> use the idea?</summary>

"Converting there and back gives the original", e.g. `parse(format(x)) == x`.
The money module's parse and format are a natural round-trip pair (a good
property to test), and Chapter 10's `from_roman` used a round trip to reject
non-canonical numerals.

</details>

<details class="predict">
<summary>From Chapter 8: <code>list.try_map</code> or <code>list.filter_map</code>: which one did <code>parse_file</code> need, and why?</summary>

Neither alone. `try_map` would stop at the first bad row, and `filter_map`
would silently drop the bad rows. `parse_file` needed both the good rows and
the errors, so it mapped every line to a `Result` and then split them.

</details>

<details class="predict">
<summary>From Chapter 5: why did adding a <code>Command</code> type make the CLI easier to extend?</summary>

Because every `case` on `Command` must be exhaustive. Adding a variant makes
the compiler point at `execute` and `run` (and anything else that matches on
commands) until the new command is handled everywhere.

</details>
