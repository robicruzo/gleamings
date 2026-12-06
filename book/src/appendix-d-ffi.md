# Appendix D: Talking to Erlang and JavaScript

Gleam runs on the BEAM, and Erlang and Elixir have decades of libraries.
When there's no Gleam package for something, you can call Erlang (or
JavaScript, on that target) directly through the **foreign function
interface**. You did this once already, in Chapter 11, to set an exit code.

The code is in `listings/appendix/ffi`.

## Calling existing Erlang functions

```gleam
{{#include ../../listings/appendix/ffi/src/ffi.gleam:existing}}
```

An `@external(erlang, "module", "function")` attribute followed by a
function *signature without a body* says: "this function is implemented by
`module:function` in Erlang, and here is its Gleam type." Calls look like
any other Gleam call: `ffi.seq(1, 4)` returns `[1, 2, 3, 4]`.

**The compiler trusts you.** It can't check that `lists:seq` really takes
two integers and returns a list of integers. If the type you write is wrong,
you get crashes or nonsense at runtime, the very thing Gleam otherwise
protects you from. Keep FFI functions few and small, and test them.

## Writing your own Erlang

Put an `.erl` file in `src/`, and Gleam compiles it along with your code:

<span class="filename">Filename: src/ffi_helpers.erl</span>

```erlang
{{#include ../../listings/appendix/ffi/src/ffi_helpers.erl:all}}
```

```gleam
{{#include ../../listings/appendix/ffi/src/ffi.gleam:own}}
```

By convention the Erlang module is named after the Gleam module with a
`_ffi` or `_helpers` suffix, and it's kept tiny: just enough Erlang to
translate between the two worlds, with any real logic in Gleam.

## How Gleam values look in Erlang

To write FFI code you need to know how Gleam's types are represented:

| Gleam | Erlang |
|-------|--------|
| `Int` | integer |
| `Float` | float |
| `String` | a UTF-8 binary, `<<"text"/utf8>>` (*not* a charlist) |
| `Bool` | the atoms `true` and `false` |
| `Nil` | the atom `nil` |
| `List(a)` | a list |
| `#(a, b)` | a tuple `{A, B}` |
| `Ok(x)` / `Error(e)` | `{ok, X}` / `{error, E}` |
| `Some(x)` / `None` | `{some, X}` / `none` |
| a constructor with fields, `Celsius(21.5)` | a tagged tuple, `{celsius, 21.5}` |
| a constructor without fields, `Red` | an atom, `red` |
| `fn(a) -> b` | a fun |
| `BitArray` | a binary or bitstring |

```gleam
{{#include ../../listings/appendix/ffi/src/ffi.gleam:custom_type}}
```

The commonest bug is strings. Many Erlang functions take or return
*charlists* (lists of integers) rather than binaries, so convert with
`unicode:characters_to_list` and `unicode:characters_to_binary`. Watch out
for `iolist_to_binary` on text containing non-ASCII characters: it produces
Latin-1 bytes, not UTF-8. (The first version of `describe` above made exactly
that mistake, and its test caught it.)

## JavaScript

On the JavaScript target, the attribute names a JavaScript module file and an
exported function:

```gleam
@external(javascript, "./ffi_helpers.mjs", "getEnv")
pub fn get_env(name: String) -> Result(String, Nil)
```

A function can have both attributes, one per target, so the same Gleam code
works on both. JavaScript FFI code builds Gleam values using helpers from
the compiled `gleam.mjs` module (for example the `Ok` and `Error` classes).

## Before you reach for FFI

- **Check for a package first.** [packages.gleam.run](https://packages.gleam.run)
  lists Gleam packages, and many wrap Erlang libraries already.
- **Erlang and Elixir packages from Hex** can be added with `gleam add`
  like Gleam ones. You still need FFI declarations to call them, but no
  Erlang source of your own.
- **Keep the boundary narrow.** One small module of FFI declarations, with a
  safe, well-typed Gleam API on top, is easy to test and easy to replace.
