# Processes: Ten Thousand Tiny Computers

Everything so far could have been written in any functional language. This
chapter is where Gleam and the BEAM start doing things that are genuinely
hard elsewhere.

## What a BEAM process is

When people say "process" they usually mean an operating system process:
heavy, with its own memory space, taking milliseconds to start. Or they mean
a thread: lighter, but sharing memory with every other thread, which is the
root of every race condition you've ever heard of.

A **BEAM process** is neither. It's closer to a tiny independent computer
that lives inside the virtual machine:

- **It's cheap.** A new process starts with a few hundred words of memory
  (327 words, about 2.6 KB, on a 64-bit machine) and takes a few
  microseconds to spawn. Running hundreds of thousands at
  once is normal; millions is possible.
- **It's isolated.** Each process has its own heap. No process can read or
  change another's memory. There is nothing to lock, because nothing is
  shared.
- **It communicates by message passing.** Processes send each other
  messages, which are copied into the recipient's **mailbox**. That's the
  *only* way they interact.
- **It's scheduled fairly.** The BEAM runs one scheduler thread per CPU
  core and switches between processes preemptively, every few thousand
  operations. One busy process can't freeze the others, which is why BEAM
  systems stay responsive under load.
- **It fails alone.** A crash takes down only that process (and, if you
  choose, the processes linked to it). The rest of the system carries on.

Python can't really do this. Threads share memory and the GIL limits
parallelism; `asyncio` tasks are cheap but cooperative, so one blocking call
stalls everything; `multiprocessing` gives isolation at the cost of heavy OS
processes. The BEAM gives you cheap, isolated, preemptive, parallel
processes, and that's the foundation the rest of this book builds on.

Immutability (Chapter 3) is what makes it work. Since no value can change,
copying a message is always safe, and a process's state can only change by
the process itself handling a message.

Everything in this chapter uses the `gleam/erlang/process` module from the
[`gleam_erlang`](https://hexdocs.pm/gleam_erlang/) package:

```console
$ gleam add gleam_erlang
```

The code is in `listings/ch13/processes`.

## Spawning a process and getting an answer

<span class="filename">Filename: src/basics.gleam</span>

```gleam
{{#include ../../listings/ch13/processes/src/basics.gleam:spawn}}
```

<span class="caption">Listing 13-1: Spawn a process, and wait for it to send a result back</span>

Three new ideas:

1. **`process.new_subject()`** creates a `Subject(String)`: a typed address
   for sending messages to *the process that created it*. Think of it as a
   return envelope with our address on it. The type parameter says what may
   be sent: only Strings can go to this subject, and the compiler enforces it.
2. **`process.spawn(fn() { ... })`** starts a new process running that
   function. The function is a closure, so the new process gets a copy of
   `results`. It computes the answer and sends it back.
3. **`process.receive(results, within: 1000)`** waits up to 1000
   milliseconds for a message on that subject. It returns a `Result`, because
   the message might never come. Only the process that created a subject can
   receive from it, but any process can send to it.

<div class="box">

**Subjects are Gleam's typed version of Erlang's mailboxes.** In Erlang, any
message of any shape can arrive in a process's mailbox, and receiving is a
pattern match over "whatever's in there". A Gleam `Subject(t)` is a tagged
channel into the mailbox that only carries `t`, so the compiler knows exactly
what each receive can return.

</div>

## Some guarantees, and one non-guarantee

```gleam
{{#include ../../listings/ch13/processes/src/basics.gleam:order}}
```

<span class="caption">Listing 13-2: Messages from one sender arrive in the order they were sent</span>

Messages between a single pair of processes arrive in the order they were
sent. Messages from *different* senders can interleave in any order.

```gleam
{{#include ../../listings/ch13/processes/src/basics.gleam:timeout}}
```

<span class="caption">Listing 13-3: Waiting for a message that never comes</span>

Always receive with a timeout unless you're certain a message will come.
`process.receive_forever` exists, and you'll use it in a moment, but a
process stuck forever waiting for a reply that will never arrive is the
BEAM's version of a deadlock.

## A hundred thousand processes

Let's see how cheap processes really are:

<span class="filename">Filename: src/many.gleam</span>

```gleam
{{#include ../../listings/ch13/processes/src/many.gleam:many}}
```

<span class="caption">Listing 13-4: Spawning 100,000 processes</span>

Each process computes one square and sends it home. The main process
collects exactly `n` replies, so it knows when it's done. The replies arrive
in whatever order the scheduler happens to run things, which doesn't matter
for a sum. On a laptop, spawning and collecting 100,000 processes takes a
fraction of a second, startup included. Try it with a million.

(Spawning a process per multiplication is silly, of course: the work is far
smaller than the overhead. The point is that the overhead is small enough
that "one process per request", "one process per user", or "one process per
game entity" is a perfectly reasonable design.)

## A process with state

Processes can run forever, and a process that loops can hold **state**:
the arguments to its loop function. Here's a counter, written by hand:

<span class="filename">Filename: src/counter.gleam</span>

```gleam
{{#include ../../listings/ch13/processes/src/counter.gleam:messages}}
```

<span class="caption">Listing 13-5: The messages a counter understands</span>

The message type is the process's **protocol**: everything you can ask it to
do. `Get` carries a `Subject(Int)`, which is the return envelope the counter
uses to reply.

```gleam
{{#include ../../listings/ch13/processes/src/counter.gleam:start}}
```

<span class="caption">Listing 13-6: Starting the counter with a handshake, and its loop</span>

Two techniques here:

- **The handshake.** A subject can only be received from by the process that
  created it, so the *counter* must create its own inbox. It then sends that
  inbox back to the starter over a temporary `handshake` subject. After the
  handshake, the starter holds the counter's address.
- **The loop.** `loop(inbox, count)` waits for a message, handles it, and
  calls itself with the *new* state. That's Chapter 2's trick of threading
  state through recursion, now running forever in its own process. The
  recursive calls are tail calls, so the loop runs in constant memory, for
  as long as the program runs.

Callers shouldn't need to know any of this, so we wrap the protocol in
ordinary functions:

```gleam
{{#include ../../listings/ch13/processes/src/counter.gleam:api}}
```

<span class="caption">Listing 13-7: A friendly API over the message protocol</span>

`process.call` packages the request-and-reply pattern: it creates a
temporary subject, builds the message by passing that subject to the function
you give (`Get` is a constructor, so it's already a function from
`Subject(Int)` to `Message`), sends it, and waits for the reply. If no reply
comes within the timeout, `call` **crashes** the caller. Waiting forever is
worse.

This is a complete, concurrent, stateful service. Many processes can
increment the same counter at the same time, and there are no race
conditions, because the counter handles one message at a time. **A process
that owns state and serialises access to it through messages** is the
central design pattern of the BEAM. Chapter 14 introduces the library
abstraction for it, the actor, which removes all the boilerplate.

## Waiting for several kinds of message

A process often needs to wait on several subjects at once. A **selector**
combines them:

<span class="filename">Filename: src/selecting.gleam</span>

```gleam
{{#include ../../listings/ch13/processes/src/selecting.gleam:selector}}
```

<span class="caption">Listing 13-8: Waiting for whichever message arrives first</span>

The two subjects carry different types (`Float` and `String`), so
`select_map` converts each into a common `Event` type as it's received.
The constructors `Temperature` and `Alarm` are the conversion functions.
`selector_receive` returns whichever message arrives first. Here the
temperature is sent after 10ms and the alarm after 20ms, so we get
`Temperature(21.5)`.

## When processes crash

`process.spawn` **links** the new process to its parent: if either one
crashes, the other is taken down too. That's usually what you want. A
helper that crashes halfway through your work should not leave you waiting
for a reply that will never come.

When you want to *observe* a crash without dying from it, start the process
unlinked and **monitor** it:

<span class="filename">Filename: src/monitoring.gleam</span>

```gleam
{{#include ../../listings/ch13/processes/src/monitoring.gleam:monitor}}
```

<span class="caption">Listing 13-9: Monitoring a process that crashes</span>

A monitor delivers a `ProcessDown` message when the watched process exits,
with the reason: `Normal`, `Killed`, or `Abnormal(details)`. Links and
monitors are the raw material for supervisors (Chapter 15), which watch
processes and restart them when they fail.

Here's the whole demo program from `src/processes.gleam` running:

```text
{{#include ../../listings/ch13/processes/output.txt}}
```

The crash report at the end comes from the BEAM's logger: the crashed
process was logged, with the exact error, file, and line, while our program
carried on and printed its answer first. That's "let it crash" in
miniature.

## Summary

- BEAM processes are cheap, isolated, preemptively scheduled, and
  communicate only by copying immutable messages.
- `process.new_subject()` makes a typed address for the current process;
  anyone can `send` to it, only its owner can `receive`.
- Always `receive` with a timeout; `process.call` does request-and-reply
  and crashes the caller on timeout.
- A process holds state by looping with the state as an argument; a message
  type defines its protocol, and a function API hides the plumbing.
- Selectors wait on several subjects at once, converting each to a common
  type.
- `spawn` links (crash together); `spawn_unlinked` plus `monitor` lets you
  observe a crash.

## Exercises

```console
$ ./gleamings 13
```

Six exercises: a timeout wrapper, an order-preserving `parallel_map`, a race
between two functions, crash detection with monitors, and a long-running
"shouter" service with a handshake and a `call`-based API. Each test has a
5-second limit, so a forgotten reply shows up as a timeout rather than
hanging forever.

## Rate yourself

<div class="skill-check" data-skill="processes"></div>

## Review

<details class="predict">
<summary>From Chapter 3: why is it safe for the BEAM to copy messages between processes without locks?</summary>

Values are immutable. A message can't be modified after it's sent, by the
sender or anyone else, so there's no shared mutable state to protect.

</details>

<details class="predict">
<summary>From Chapter 8: <code>process.call</code> crashes if no reply arrives in time. Why might that be better than returning a <code>Result</code>?</summary>

A missing reply usually means the other process is broken or overloaded, a
situation the caller can't fix. Crashing lets a supervisor restart things
cleanly ("let it crash"). Callers that *can* handle it can use
`process.receive` with a timeout instead.

</details>

<details class="predict">
<summary>From Chapter 6: why does the counter's <code>loop</code> not run out of memory, even after millions of messages?</summary>

Every recursive call to `loop` is a tail call, so the BEAM reuses the stack
frame. The loop runs in constant memory.

</details>
