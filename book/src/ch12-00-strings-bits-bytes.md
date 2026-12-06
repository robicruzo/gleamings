# Strings, Bits, and Bytes

Erlang was built at Ericsson to run telephone switches, which spend their
days taking apart and putting together binary protocol messages. That
heritage gives the BEAM something few platforms have: **pattern matching
on raw bits and bytes**, as easily as you match on lists. Gleam exposes
it through *bit arrays*. This short chapter covers text first (because
"how long is this string?" has three answers), then bit arrays, then a
binary protocol you'll be able to read and write in a dozen lines.

The code is in `listings/ch12/bits`.

## Three ways to measure a string

A Gleam `String` is UTF-8 text. But "how long is it?" depends on what you
count:

<span class="filename">Filename: src/text.gleam</span>

```gleam
{{#include ../../listings/ch12/bits/src/text.gleam:three_lengths}}
```

<span class="caption">Listing 12-1: Graphemes, code points, and bytes</span>

| Text | graphemes | code points | bytes |
|------|-----------|-------------|-------|
| `"cafe"` | 4 | 4 | 4 |
| `"café"` | 4 | 4 | 5 |
| `"👍🏽"` | 1 | 2 | 8 |

- A **grapheme** is what a human calls a character. `string.length`,
  `string.reverse`, `string.slice`, and `string.to_graphemes` all work in
  graphemes, so they don't break emoji or accented letters apart.
- A **code point** is a Unicode number. 👍🏽 is two of them: the thumbs-up and
  a skin-tone modifier.
- A **byte** is what's actually stored. `é` takes two bytes in UTF-8, and
  each of those code points takes four.

Python's `len()` counts code points, which is why `len("👍🏽") == 2` in
Python. Gleam's choice of graphemes is almost always what you want for text
shown to people. Use bytes when you're dealing with storage, network limits,
or protocols.

## Walking a string

`string.pop_grapheme` splits off the first grapheme, giving you the
same "first and rest" recursion as lists:

```gleam
{{#include ../../listings/ch12/bits/src/text.gleam:pop}}
```

<span class="caption">Listing 12-2: Recursing over graphemes</span>

You can also convert to a list with `string.to_graphemes` and use
everything from Chapters 6 and 7. And remember string prefix patterns from
Chapter 5, which combine with alternatives:

```gleam
{{#include ../../listings/ch12/bits/src/text.gleam:prefix}}
```

<span class="caption">Listing 12-3: Matching on prefixes</span>

## Building big strings

`<>` creates a new string each time. When you're assembling a large output
piece by piece (HTML, CSV, a long report), use a `StringTree`, which
collects the pieces and joins them once at the end:

```gleam
{{#include ../../listings/ch12/bits/src/text.gleam:tree}}
```

<span class="caption">Listing 12-4: Building output with `string_tree`</span>

On the BEAM, a `StringTree` is an "iolist", the structure Erlang uses
for efficient I/O. Web servers can send it to a socket without ever
flattening it into one string, which is why `wisp` (Chapter 17) accepts
string trees as response bodies.

## Bit arrays

A bit array is a sequence of bits. Literals are written between `<<` and
`>>`, as a list of **segments**:

<span class="filename">Filename: src/wire.gleam</span>

```gleam
{{#include ../../listings/ch12/bits/src/wire.gleam:literals}}
```

<span class="caption">Listing 12-5: Bit array literals</span>

<details class="predict">
<summary>Predict: what bytes does each literal produce?</summary>

<span class="answer-label">Answer:</span>

- `<<1, 2, 3>>` is three bytes: by default each segment is an 8-bit integer.
- `<<256:size(16)>>` is `<<1, 0>>`: 256 as a 16-bit big-endian integer.
- `<<256:size(16)-little>>` is `<<0, 1>>`: the same number, little-endian.
- `<<-1:size(8)>>` is `<<255>>`: negative numbers use two's complement.
- `<<1.5:float>>` is eight bytes, a 64-bit IEEE float.
- `<<"hi":utf8>>` is `<<104, 105>>`, the UTF-8 bytes of the text.
- `<<0b101:size(3), 0b11111:size(5)>>` is one byte, `0b10111111`: segments
  don't have to line up with byte boundaries.

</details>

The segment options you'll use most:

| Option | Meaning |
|--------|---------|
| `size(n)` | the segment is *n* bits (for integers) |
| `big`, `little` | byte order (big-endian is the default) |
| `signed`, `unsigned` | how to read an integer in a *pattern* |
| `float` | a 64-bit float (or `size(32)` for 32-bit) |
| `utf8` | a string encoded as UTF-8 |
| `bytes`, `bits` | the rest (or a sized chunk) as a bit array |
| `bytes-size(n)` | exactly *n* bytes |

`signed` only makes sense when *reading*. Writing `-1` into 8 bits produces
the same bits whether you think of them as signed or not, and the compiler
tells you so if you try to use `signed` in a value.

## Pattern matching on bytes

Here's where it gets good. A PNG file starts with an 8-byte signature,
then a chunk called `IHDR` holding the image's width, height, and bit
depth. Reading those out is one pattern:

```gleam
{{#include ../../listings/ch12/bits/src/wire.gleam:png}}
```

<span class="caption">Listing 12-6: Reading a PNG header with a single pattern</span>

The pattern checks the signature, skips the chunk length, checks for the
`"IHDR"` tag, reads three integers of the right sizes, and ignores the rest.
If any part doesn't match (wrong signature, file too short), the whole
pattern fails and we return `Error(Nil)`. Compare that with Python, where
you'd reach for the `struct` module, index arithmetic, and a separate
length check.

## A binary protocol

Text formats like JSON are friendly, but binary formats are smaller and
faster to parse. Here's a tiny protocol for a multiplayer game, with an
encoder and a decoder:

```gleam
{{#include ../../listings/ch12/bits/src/wire.gleam:protocol}}
```

<span class="caption">Listing 12-7: Encoding and decoding messages</span>

Each message starts with a one-byte tag. `Chat` is the interesting one: the
sender's name is prefixed with its length in one byte, and the text with its
length in two. In the decoder's pattern, `from_length:size(8)` reads the
length, and **a later segment uses it**: `from:bytes-size(from_length)`.
The pattern is self-describing. If the message is truncated, the size
doesn't match, and decoding fails safely.

```text
{{#include ../../listings/ch12/bits/output.txt}}
```

That's `Chat(from: "ana", text: "hi!")` as raw bytes, as hex
(`bit_array.base16_encode`), and as base64 (`bit_array.base64_encode`), all
in ten bytes. The equivalent JSON would be about four times bigger.

<div class="box">

**Name clashes with Erlang.** If you create a module called `binary.gleam`,
the compiler refuses: Erlang already ships a module named `binary`, and
loading yours would replace it. The error message says exactly this. Pick
another name (this chapter uses `wire`).

</div>

## Summary

- Strings are UTF-8; `string` functions work in graphemes; use
  `to_utf_codepoints` for code points and `bit_array.from_string` for bytes.
- Recurse over text with `string.pop_grapheme` or `string.to_graphemes`;
  match prefixes with `"prefix" <> rest`.
- Build large strings with `string_tree`.
- Bit arrays (`<<...>>`) are built from segments with sizes, endianness, and
  types; segments needn't align to bytes.
- Bit array patterns parse binary formats declaratively, and later segments
  can use sizes read by earlier ones.

## Exercises

```console
$ ./gleamings 12
```

Seven exercises: a Unicode-aware palindrome check, a Caesar cipher over code
points, UTF-8 byte counts, reading and formatting RGB colours, decoding a
packet with sub-byte fields, and summing a stream of 16-bit integers with a
recursive bit array pattern.

## Rate yourself

<div class="skill-check" data-skill="binary"></div>

## Review

<details class="predict">
<summary>From Chapter 11: why does <code>tally</code> store money as integer cents?</summary>

Floats can't represent most decimal fractions exactly (0.10 among them),
so sums drift. Integer cents are exact.

</details>

<details class="predict">
<summary>From Chapter 11: what does <code>@external(erlang, "erlang", "halt")</code> do?</summary>

It declares a Gleam function implemented by an existing Erlang function,
`erlang:halt/1`, giving it a Gleam type. That's the foreign function
interface.

</details>

<details class="predict">
<summary>From Chapter 6: what makes <code>sum_u16</code>'s helper a loop rather than a deep recursion?</summary>

The recursive call is in tail position (nothing happens after it returns),
and the running total travels as an accumulator argument, so it runs in
constant stack space.

</details>
