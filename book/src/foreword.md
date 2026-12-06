# Foreword: Why Gleam, Why Now

Most programmers meet functional programming sideways. You write
`df %>% filter(x > 3) %>% summarise(total = sum(y))` in R and notice that you
never changed `df`, you just described a *pipeline* of transformations. Or you
write a list comprehension in Python and realise it is cleaner than the loop it
replaced. Or someone tells you that your bug happened because two parts of the
program were both changing the same dictionary.

These moments point at the same idea: **programs are easier to understand
when data doesn't change underneath you, and when behaviour is built by
combining small functions.** Functional programming is what you get when you
take that idea seriously and design a whole language around it.

Plenty of languages do that. Why Gleam?

**Gleam is small.** You can hold the whole language in your head. There are
no classes, no inheritance, no macros, no exceptions, no `null`, no loops, and
no type classes. That sounds like a list of missing features. In practice it
means there is usually *one* obvious way to write something, and code written
by strangers looks like code you wrote.

**Gleam is typed, and the types are on your side.** The compiler infers almost
every type, so you rarely write them, but it checks every one. When you get
something wrong, it tells you in plain English where, why, and often how to
fix it. If you come from Python, this is the biggest change: a whole class of
bugs (calling a method on `None`, misspelling a dictionary key, forgetting a
case) becomes a compile error you see in seconds instead of a crash you see in
production.

**Gleam runs on the BEAM.** The Erlang virtual machine has been running
telephone switches, messaging systems (WhatsApp, Discord) and payment
platforms for decades. It gives you millions of lightweight processes, message
passing instead of shared memory, and *supervisors* that restart the parts of
your program that crash. Gleam gives you all of that with static types.

**Gleam is a great first functional language.** Haskell will teach you a lot,
but you will spend weeks on category theory before you build a web server.
Elixir and Erlang will teach you the BEAM, but without a type checker to
catch your mistakes while you learn. Gleam gets you to working, concurrent,
typed programs quickly, and the habits it builds carry over to every other
language you write, Python included.

This book is the one I wish I had: a "chapter 0" that covers the basics in a
few pages, a real project in the second chapter, a chapter for each idea that
actually changes how you think, and enough of the BEAM at the end that you can
build things that would be hard in any other language.

Let's go.
