# Project: A Guessing Game

Let's write a real program. It's a classic: the computer picks a random
number between 1 and 100, you guess, and it tells you whether your guess is
too small, too big, or right. It keeps going until you win.

This chapter uses ideas you haven't formally met: `Result`, pattern
matching, recursion, custom types, guards. That's deliberate. Seeing them in a
working program first gives the later chapters something to hang on. Don't
worry about understanding every detail on the way through; focus on the
*shape* of the solution. Each concept gets its own chapter later.

## Setting up the project

```console
$ gleam new guessing_game
$ cd guessing_game
$ gleam add input
```

The standard library can print, but it can't read from the keyboard, because
Gleam also runs in browsers where "the keyboard" means something else. The
tiny [`input`](https://hexdocs.pm/input/) package fills the gap. `gleam add`
downloads it from Hex and adds it to `gleam.toml`:

```toml
[dependencies]
gleam_stdlib = ">= 1.0.0 and < 2.0.0"
input = ">= 1.0.1 and < 2.0.0"
```

## Reading a guess

Replace `src/guessing_game.gleam` with this:

<span class="filename">Filename: src/guessing_game.gleam</span>

```gleam
{{#include ../../listings/ch02/01_read_guess/src/guessing_game.gleam}}
```

<span class="caption">Listing 2-1: Read a guess and print it back</span>

```console
$ gleam run
Guess the number!
Please input your guess: 42
You guessed: 42
```

Most of this is familiar from Chapter 1. The new part is this line:

```gleam
let assert Ok(guess) = input.input(prompt: "Please input your guess: ")
```

`input.input` prints the prompt and waits for a line of text. But reading
input *can fail*: the user might press Ctrl+D, or the input might be a file
that has run out. So `input.input` doesn't return a `String`. It returns a
`Result(String, Nil)`, which is either `Ok("whatever they typed")` or
`Error(Nil)`.

This is the most important habit in Gleam: **things that can fail say so in
their type**. There are no exceptions to forget to catch. If a function can
fail, its return type tells you, and the compiler won't let you use the
value without dealing with the failure.

`let assert` is the bluntest way to deal with it. It says: "I'm sure this
is an `Ok`; take the string out of it and call it `guess`. If I'm wrong,
crash the program." That's fine for a first draft, and we'll replace it
soon.

Notice `prompt:` too. It's a **labelled argument**: the function's author
gave the argument a name you can (and here, should) use at the call site.
It makes calls read like sentences.

## Generating a secret number

```gleam
{{#include ../../listings/ch02/02_secret/src/guessing_game.gleam:secret}}
```

<span class="caption">Listing 2-2: Picking the secret (excerpt)</span>

`int.random(100)` returns a random Int from 0 up to, but not including,
100. Adding 1 shifts the range to 1–100. We print the secret for now so we
can test the program. That line comes out at the end.

## Comparing the guess

Now the interesting part. Here's a first attempt at comparing the guess
with the secret:

<span class="filename">Filename: src/guessing_game.gleam</span>

```gleam,does_not_compile
{{#include ../../listings/ch02/broken/compare_string/src/guessing_game.gleam}}
```

<span class="caption">Listing 2-3: A first attempt at comparing. It doesn't compile!</span>

```text
{{#include ../../listings/ch02/broken/compare_string/output.txt}}
```

`int.compare` compares two Ints, but `guess` is a `String`: it's whatever
characters the user typed. Python would let this through and fail later (or
worse, compare a string with a number and quietly give a meaningless
answer). Gleam stops us here, at compile time.

We need to *parse* the string into a number. That can fail too ("hello"
isn't a number), so `int.parse` returns a `Result(Int, Nil)`. This time,
instead of `let assert`, we handle both possibilities with `case`:

```gleam
{{#include ../../listings/ch02/03_compare/src/guessing_game.gleam:parse}}
```

<span class="caption">Listing 2-4: Parsing the guess and comparing it (excerpt)</span>

Read the outer `case` as: *if `int.parse` gave us an `Error`, complain; if
it gave us `Ok` with a number inside, call that number `number` and carry
on.* The pattern `Ok(number)` does two jobs at once: it checks which variant
we have, and it pulls the value out. That's **pattern matching**, and you'll
use it constantly.

`string.trim` removes surrounding whitespace first, so that " 42 " parses
too.

The inner `case` matches on the result of `int.compare`, which returns an
`Order`: one of `order.Lt` (less than), `order.Eq` (equal), or `order.Gt`
(greater than). `Order` is defined in the `gleam/order` module, so we write
the module name in front of each variant.

And remember exhaustiveness checking from Chapter 1: if you delete any of
those branches, the program won't compile. You *can't* forget to handle the
invalid-input case, or the "you win" case.

## Allowing multiple guesses

We want the game to keep asking until the player wins. In Python you'd
reach for `while True:` and a `break`. Gleam has no loops at all.
Instead, a function **calls itself**:

<span class="filename">Filename: src/guessing_game.gleam</span>

```gleam
{{#include ../../listings/ch02/04_loop/src/guessing_game.gleam:play}}
```

<span class="caption">Listing 2-5: The game loop, written as a recursive function</span>

`play` asks for a guess and decides what to do. If the guess is wrong or
invalid, it prints a message and then calls `play(secret)` again: that's
"go round the loop again". When the guess is right, it prints "You win!"
and *doesn't* call itself, and that's "break". `main` now just picks the
secret and calls `play(secret)` once.

<div class="box">

**Won't this overflow the stack?** In many languages a function that calls
itself thousands of times crashes with a stack overflow. In Gleam it
doesn't, *as long as the recursive call is the very last thing the function
does*. That's called a **tail call**, and the BEAM turns it into a jump, so
it runs in constant memory, exactly like a loop. Every recursive call in
`play` is in tail position, so the player can guess forever. Chapter 6 has
the details.

</div>

We also replaced `let assert` with a `case` on `input.input`. If input runs
out, we say goodbye instead of crashing.

## Functional core, imperative shell

The program works, but `play` mixes three jobs: talking to the user,
interpreting their input, and applying the game's rules. That makes it hard
to test, because the rules are tangled up with keyboard input.

A habit that will serve you in every language: **keep the decisions pure and
push the side effects to the edges.** Pure functions take values and return
values. They don't print, read input, or look at the clock, which makes them
trivially testable. The "shell" around them does the I/O and calls them.

Here's the final version. First, the pure core:

<span class="filename">Filename: src/guessing_game.gleam</span>

```gleam
{{#include ../../listings/ch02/05_final/src/guessing_game.gleam:core}}
```

<span class="caption">Listing 2-6: The game's rules, as pure functions</span>

Three new things:

1. **A custom type.** `Verdict` has exactly three possible values: `TooLow`,
   `TooHigh`, and `Correct`. It says what the game *means*, in its own
   vocabulary, instead of reusing `Order`. It's like a Python `Enum`, but
   Chapter 5 shows these types can also carry data.
2. **A guard.** `Ok(n) if n < 1 || n > 100 -> ...` matches only when the
   pattern matches *and* the condition holds.
3. **A richer error.** `parse_guess` returns `Result(Int, String)`: the
   error now carries a message explaining what went wrong.

And the imperative shell, which is now just plumbing:

```gleam
{{#include ../../listings/ch02/05_final/src/guessing_game.gleam:shell}}
```

<span class="caption">Listing 2-7: The I/O shell</span>

Look at `attempt`. We want to count guesses, and in Python we'd write
`attempts += 1`. Gleam can't change a variable, so instead **the state
travels as an argument**: each recursive call passes `attempt + 1`, or the
same `attempt` when the input was invalid and shouldn't count. This trick
of threading state through recursive calls replaces almost every mutable
variable you've ever written, and it's what actors do in Chapter 14.

## Testing the core

Because the rules are pure, testing them needs no keyboard and no
randomness:

<span class="filename">Filename: test/guessing_game_test.gleam</span>

```gleam
{{#include ../../listings/ch02/05_final/test/guessing_game_test.gleam:all}}
```

<span class="caption">Listing 2-8: Tests for the pure core</span>

```console
$ gleam test
.....
5 passed, no failures
```

`import guessing_game.{Correct, TooHigh, TooLow}` imports the module and
also brings those three constructors into scope **unqualified**, so the
tests can write `TooLow` instead of `guessing_game.TooLow`.

A sample game:

```console
$ gleam run
Guess the number between 1 and 100!
Guess #1: fifty
Please type a whole number.
Guess #1: 50
Too big!
Guess #2: 25
Too small!
Guess #3: 37
Too big!
Guess #4: 31
You win! It took you 4 guesses.
```

## What just happened

In about 70 lines you used most of what makes Gleam *Gleam*:

| You used | Explained in |
|----------|--------------|
| `let`, immutability, no reassignment | Chapter 3 |
| labelled arguments, functions in modules | Chapter 4 |
| custom types, `case`, patterns, guards | Chapter 5 |
| recursion instead of loops; tail calls | Chapter 6 |
| `Result`, `let assert`, errors as values | Chapter 8 |
| `import`, `pub`, qualified and unqualified imports | Chapter 9 |
| tests with gleeunit and `assert` | Chapter 10 |

## Challenges

Try these in your own copy of the project. There's no single right answer.

1. Remove the line that prints the secret, if it's still there.
2. Give the player at most 7 guesses. (Hint: `play` already knows the attempt
   number.)
3. After a win, ask "Play again? (y/n)" and start a new game with a new
   secret if they say yes.
4. Add difficulty levels: easy (1–10), normal (1–100), hard (1–1000). Where
   does the range need to change? Does `parse_guess` need a new argument?

## Exercises

```console
$ ./gleamings 2
```

Three small functions you could drop into the game: a hot/cold hint, a
yes/no parser for "play again?", and a "guesses left" message.

## Rate yourself

<div class="skill-check" data-skill="basics"></div>
<div class="skill-check" data-skill="testing"></div>

## Review

<details class="predict">
<summary>From Chapter 1: what are the four parts of every Gleam compiler error?</summary>

A title, the location (file:line:column), the offending code underlined, and
an explanation (often "expected this type, found that one").

</details>

<details class="predict">
<summary>From Chapter 0: what does <code>"Score: " &lt;&gt; 42</code> do?</summary>

It doesn't compile. `<>` joins two Strings, and `42` is an Int. You need
`"Score: " <> int.to_string(42)`.

</details>
