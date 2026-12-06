# Actors: Processes with a Protocol

At the end of Chapter 13 you wrote a counter process by hand: a message
type, a handshake to get the process's subject, a recursive loop, and
functions wrapping `send` and `call`. That pattern (a process that owns some
state and changes it only in response to messages) is so common that OTP,
Erlang's standard library for building systems, has a name and an
abstraction for it. Erlang calls it `gen_server`. Gleam calls it an
**actor**, from the [`gleam_otp`](https://hexdocs.pm/gleam_otp/) package:

```console
$ gleam add gleam_otp
```

The code is in `listings/ch14/actors`.

## The counter, again

<span class="filename">Filename: src/counter.gleam</span>

```gleam
{{#include ../../listings/ch14/actors/src/counter.gleam:all}}
```

<span class="caption">Listing 14-1: The Chapter 13 counter as an actor</span>

Compare it with Listings 13-5 to 13-7. The handshake and the loop are gone.
What's left is only what's specific to *this* actor:

- **the state**: an `Int`, starting at `0` (`actor.new(0)`);
- **the protocol**: the `Message` type;
- **the behaviour**: `handle_message(state, message) -> actor.Next(state, message)`.

The handler is a pure function from the current state and one message to
the next state (plus any messages it sends). It returns
`actor.continue(new_state)` to keep going, or `actor.stop()` to shut down.
The actor library does the receiving, the looping, and the bookkeeping
around them.

`actor.start` returns `Result(actor.Started(data), actor.StartError)`. A
`Started` holds the actor's `pid` and its `data`, which for `actor.new` is
the `Subject` you send messages to. Starting can fail (for example, if
initialisation crashes or times out), so it's a `Result`.

You get more than less typing. An actor started this way works with OTP's
debugging and tracing tools (the `sys` module), shuts down cleanly when its
parent does, and, most importantly, can be placed under a **supervisor**,
which is the subject of Chapter 15.

## `send` and `call`

There are two ways to talk to an actor:

- **`actor.send(subject, message)`** (the same as `process.send`) is
  fire-and-forget. It returns immediately, and you don't learn when or
  whether the message was handled. Use it for commands where you don't need
  an answer: `Increment`.
- **`actor.call(subject, waiting: ms, sending: make_message)`** sends a
  message containing a fresh reply subject, then waits for the reply. Use it
  when you need an answer, or need to know the work is done. If the reply
  doesn't arrive in time, the *caller* crashes.

Since the actor processes one message at a time, a `call` also acts as a
synchronisation point: when `counter.get` returns, every `Increment` *you*
sent earlier has been handled. (Messages from a single sender arrive in
order, as you saw in Chapter 13.)

## A more serious actor: a store with expiry

Here's a key-value store, the kind of cache you'd put in front of a slow
database. Entries can be stored with a time limit, after which they
disappear. This shows three new techniques: hiding the protocol entirely,
giving an actor access to its own subject, and timers.

<span class="filename">Filename: src/store.gleam</span>

```gleam
{{#include ../../listings/ch14/actors/src/store.gleam:types}}
```

<span class="caption">Listing 14-2: An opaque handle, a private protocol, and private state</span>

`Store` is an **opaque type** (Chapter 9) wrapping the actor's subject.
`Message` isn't even public. Other modules can't send arbitrary messages to
the store. They have to use the functions this module provides, so the
protocol can change freely.

The state includes `self`, the actor's own subject. It needs it to send
itself a message later, when an entry expires. To get it, start the actor
with an **initialiser**:

```gleam
{{#include ../../listings/ch14/actors/src/store.gleam:start}}
```

<span class="caption">Listing 14-3: Starting an actor with an initialiser</span>

`actor.new_with_initialiser` runs a function *inside the new process* before
it starts handling messages. The function receives the actor's subject and
returns the initial state (`actor.initialised`) along with what `start`
should hand back to the caller (`actor.returning`): here, the opaque
`Store`. The `1000` is how many milliseconds initialisation may take.
Initialisers are also where you'd open a file, connect to a database, or
subscribe to other processes, all things that must happen inside the actor
itself.

```gleam
{{#include ../../listings/ch14/actors/src/store.gleam:handle}}
```

<span class="caption">Listing 14-4: Handling messages, including a timer message to itself</span>

`process.send_after(subject, milliseconds, message)` asks the BEAM to
deliver a message later. When a `PutFor` arrives, the store saves the entry
and schedules an `Expire` message to itself.

There's a subtle bug waiting here, and the `version` field prevents it.
Suppose you store `"renewed"` for 30ms, then 10ms later overwrite it with a
permanent value. The old `Expire` message still arrives at 30ms. Without
versions, it would delete the *new* value. So every write gets a fresh
version number, each `Expire` carries the version it was scheduled for, and
an `Expire` for an outdated version is ignored. The listing's tests check
exactly this scenario.

That kind of reasoning is much easier in an actor than with threads and
locks: every message is handled to completion before the next one starts,
so you only ever have to think about *orderings of messages*, never about
two pieces of code running at the same time.

```gleam
{{#include ../../listings/ch14/actors/src/store.gleam:api}}
```

<span class="caption">Listing 14-5: The public API</span>

`Get(key, _)` is a function capture: a function from the reply subject to a
message, which is exactly what `actor.call` wants.

## Actors talking to actors: a chat room

Subjects are ordinary values, so they can travel inside messages. That's
how actors find each other:

<span class="filename">Filename: src/room.gleam</span>

```gleam
{{#include ../../listings/ch14/actors/src/room.gleam:room}}
```

<span class="caption">Listing 14-6: A chat room that broadcasts to its members' subjects</span>

Each member joins by sending the room a subject to deliver chat lines to.
The room's state is its member list, and it broadcasts by sending to each
member. In a real application, each member would be another process (say,
one per connected websocket), and the room never needs to know anything
about them except where to send text.

Here's the demo program in `src/actors.gleam` running all three actors:

```text
{{#include ../../listings/ch14/actors/output.txt}}
```

`"otp"` was stored for 50ms, so it's gone by the second listing. Ana sees
everything that happened in the room after she joined, in order.

## Designing with actors

Actors are a powerful tool, which makes them easy to overuse. Some rules of
thumb:

- **Pure functions first.** An actor is for *state that changes over time
  and is shared between processes*. A calculation, a parser, or a
  transformation should be a plain function. You can always call pure code
  from inside an actor's handler.
- **One actor is one queue.** An actor handles one message at a time. That's
  what makes it safe, and also what can make it a bottleneck. If every
  request in your web app goes through one actor, that actor's speed limits
  the whole app. Splitting state by key (one actor per user, per room, per
  game) scales across cores.
- **Keep handlers fast.** While a handler runs, every other message waits.
  Do slow work (network calls, big computations) in a separate process, and
  have it send the result back as a message.
- **Never `call` yourself.** An actor that calls its own subject waits for a
  reply that only it can send, and it isn't processing messages, because
  it's waiting. That's a deadlock, which `call` turns into a timeout crash.
- **Hide the protocol.** Export functions, not message constructors. Opaque
  handles like `Store` keep callers from depending on the message format.

## Summary

- An actor is a process with state, a message type, and a handler
  `fn(state, message) -> actor.Next(state, message)`.
- Build one with `actor.new(state) |> actor.on_message(handler) |> actor.start`;
  the result's `data` is the subject to send to.
- `actor.send` is fire-and-forget; `actor.call` waits for a reply and
  crashes the caller on timeout.
- `actor.new_with_initialiser` runs setup inside the actor and gives it
  its own subject; `actor.returning` chooses what `start` returns.
- `process.send_after` schedules a message; versioning protects against
  stale timers.
- Subjects are values: send them in messages to connect actors together.

## Exercises

```console
$ ./gleamings 14
```

Two actors, a bank account and a leaderboard, with their APIs already
written. You write how each one handles each message. One test fires twenty
concurrent withdrawals at an account holding exactly enough for ten, and
checks that exactly ten succeed: the actor guarantees it, with no locks in
sight.

## Rate yourself

<div class="skill-check" data-skill="actors"></div>

## Review

<details class="predict">
<summary>From Chapter 13: why did the hand-written counter need a handshake when it started?</summary>

Only the process that creates a subject can receive from it, so the counter
had to create its own inbox inside its own process, then send that subject
back to the starter. Actors do this for you.

</details>

<details class="predict">
<summary>From Chapter 9: what does making <code>Store</code> opaque buy us?</summary>

Callers can't construct a `Store`, see the subject inside, or send arbitrary
messages to it. They can only use the module's functions, so the protocol
and representation can change without breaking anyone.

</details>

<details class="predict">
<summary>From Chapter 5: the store's <code>Message</code> type has six variants. What happens if you add a seventh and forget to handle it?</summary>

The program doesn't compile. The `case` in `handle_message` is no longer
exhaustive, and the compiler names the missing variant.

</details>
