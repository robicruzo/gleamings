# Aggregating and Reporting

With clean `Transaction` values in hand, the rest is Chapter 7: pipelines
over lists.

## The summary

<span class="filename">Filename: src/tally/report.gleam</span>

```gleam
{{#include ../../listings/ch11/tally/src/tally/report.gleam:summary}}
```

<span class="caption">Listing 11-12: Summarising transactions</span>

A `Summary` is a value, not a printout. Keeping "compute" separate from
"display" means the numbers can be tested exactly, and a different front end
(JSON output, a web page in Chapter 17) could reuse them unchanged.

Categories are sorted by total, ascending, so the biggest spending
(the most negative numbers) comes first and income sinks to the bottom.
Because dicts are unordered, the sort is what makes the output deterministic.

## Queries

```gleam
{{#include ../../listings/ch11/tally/src/tally/report.gleam:queries}}
```

<span class="caption">Listing 11-13: Biggest expenses, and everything in one month</span>

## Rendering

```gleam
{{#include ../../listings/ch11/tally/src/tally/report.gleam:render}}
```

<span class="caption">Listing 11-14: Turning values into aligned text</span>

`render_summary` builds a list of lines and joins them once at the end. In
Python you might append to a string in a loop, but in Gleam, building a list
and joining it is both clearer and faster. (For very large outputs, the
`gleam/string_tree` module builds strings efficiently without joining at
all.)

```console
$ gleam run -- top data/transactions.csv 3
```

```text
{{#include ../../listings/ch11/tally/output-top.txt}}
```

```console
$ gleam run -- month data/transactions.csv 2026-02
```

```text
{{#include ../../listings/ch11/tally/output-month.txt}}
```

Notice "Flowers, roses": the quoted comma survived, thanks to the CSV parser.
