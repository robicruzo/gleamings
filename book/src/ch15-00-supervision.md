# Let It Crash: Supervision

Every program has bugs you haven't found yet. Every network sometimes
times out. Every disk eventually fills up. Most languages respond with
defensive programming: wrap everything in `try`, check every return value,
and try to put things back in a consistent state when something unexpected
happens. That code is hard to write, harder to test, and often wrong itself,
because the situations it handles are exactly the ones you didn't
anticipate.

Erlang's designers took a different approach, born from telephone switches
that had to stay up for years: **accept that processes will crash, and make
recovery automatic.** A crashed process is replaced by a fresh one, started
from a known good state. The code that does the replacing is a
**supervisor**, and a program built from supervisors and workers is a
**supervision tree**.

This chapter shows how to build one. The code is in
`listings/ch15/supervision`.

## A worker that crashes

Here's an actor with a weakness. Ask it to divide 100 by zero and it
crashes, via a `let assert` that treats a zero divisor as a bug:

<span class="filename">Filename: src/fragile.gleam</span>

```gleam
{{#include ../../listings/ch15/supervision/src/fragile.gleam:worker}}
```

<span class="caption">Listing 15-1: A worker that can be supervised</span>

Two things are new:

- **`actor.named(name)`** registers the actor under a **name**. When a
  supervisor restarts a crashed actor, the new process has a new pid and a
  new subject, so anyone holding the old subject would be talking to a dead
  process. A name stays the same across restarts:
  `process.named_subject(name)` always reaches whichever process currently
  holds the name.
- **`supervision.worker(fn() { start(name) })`** is a **child
  specification**. It doesn't start anything. It tells a supervisor *how* to
  start (and restart) this worker.

And the API:

```gleam
{{#include ../../listings/ch15/supervision/src/fragile.gleam:api}}
```

<span class="caption">Listing 15-2: The worker's API</span>

## The supervisor

<span class="filename">Filename: src/app.gleam</span>

```gleam
{{#include ../../listings/ch15/supervision/src/app.gleam:tree}}
```

<span class="caption">Listing 15-3: A supervisor with one child</span>

The `static_supervisor` module builds a supervisor whose children are known
up front. `supervisor.start` starts the supervisor, which starts each
child in order. If any child fails to start, the whole thing fails.

Now let's break it:

<span class="filename">Filename: src/supervision.gleam</span>

```gleam
{{#include ../../listings/ch15/supervision/src/supervision.gleam:main}}
```

<span class="caption">Listing 15-4: Crashing a supervised worker on purpose</span>

```console
$ gleam run
100 / 4 = 25
100 / 5 = 20
handled so far: 2
sending a zero...
=CRASH REPORT==== 5-Dec-2026::22:47:06.108184 ===
  crasher:
    registered_name: 'fragile_worker$1125'
    exception error: #{function => <<"handle_message">>,line => 18,
                       message => <<"the divisor must not be zero">>,
                       gleam_error => let_assert, ...}
    ...
=SUPERVISOR REPORT==== 5-Dec-2026::22:47:06.119102 ===
    supervisor: {<0.83.0>,gleam@otp@static_supervisor}
    errorContext: child_terminated
    ...
100 / 10 = 10
handled so far: 1
```

(The crash and supervisor reports are trimmed here; the real ones are
longer.)

Read it carefully:

1. The worker handled two messages.
2. The zero arrived, and the `let assert` failed. The worker crashed, and
   the BEAM logged a **crash report** with the exact message, file, and
   line.
3. The supervisor noticed (that's the **supervisor report**) and started a
   new worker under the same name.
4. The main program carried on, using the same named subject, and got
   correct answers.
5. "handled so far" is **1**, not 3. The new worker started from its
   initial state, `0`. The crash wiped the state, and that's the point. Whatever
   corrupted state led to the crash is gone too.

No `try`. No error handling in the worker at all. The worker's code
describes only the happy path, and the system as a whole still recovers.

<div class="box">

**Names are created once.** `process.new_name` generates a new Erlang atom
each time it's called, and atoms are never garbage collected. Create names
at program start (in `main`, as here) and pass them to whatever needs them.
Never create names in a loop or inside a process that might be restarted.

</div>

## Restart strategies

A supervisor with several children has to decide what to do when one of
them crashes. Pick a strategy when you create it:

| Strategy | When a child crashes... | Use when |
|----------|-------------------------|----------|
| `OneForOne` | restart only that child | children are independent |
| `OneForAll` | restart *every* child | children depend on each other so tightly that none can work if one is replaced |
| `RestForOne` | restart that child and every child started *after* it | later children depend on earlier ones (say, a cache that depends on a database connection) |

And each child has a **restart type**, set with `supervision.restart`:

| Restart type | Restarted when it... |
|--------------|----------------------|
| `Permanent` (default) | stops for any reason |
| `Transient` | crashes (stops abnormally), but not if it finishes normally |
| `Temporary` | never: if it stops, it stays stopped |

## When restarting isn't enough

What if the worker crashes *every* time it starts, because a config file
is missing or a database is down? Restarting it forever would just burn
CPU and fill the logs. So every supervisor has a **restart tolerance**:
by default, if it has to restart children more than **2 times in 5
seconds**, it gives up and crashes itself.

That isn't a failure of the design. It *is* the design. The crash
propagates up to the supervisor's own supervisor, which might restart a
whole subsystem, which reinitialises its config and connections from
scratch. Failures escalate up the tree until they reach a level that can
fix them, or until the top-level supervisor stops and the application
shuts down cleanly, rather than limping along in a broken state.

This test proves the escalation happens:

<span class="filename">Filename: test/supervision_test.gleam</span>

```gleam
{{#include ../../listings/ch15/supervision/test/supervision_test.gleam:give_up}}
```

<span class="caption">Listing 15-5: Three crashes in quick succession make the supervisor give up</span>

The supervisor runs inside an unlinked helper process so that, when it
gives up, its death doesn't take the test with it. The test watches the
helper with a monitor and waits for it to go down.

## Supervision trees

Supervisors can supervise supervisors. `static_supervisor.supervised(builder)`
turns a supervisor builder into a child specification, so you can nest them:

```text
                 app supervisor (OneForOne)
                 ┌──────────┴───────────┐
       database supervisor         web supervisor (RestForOne)
        (OneForAll)                ┌─────────┴────────┐
       ┌─────┴─────┐          cache worker      http server
   pool worker  pool worker
```

A crash in a pool worker restarts the database pool, and nothing else. A
crash in the cache restarts the cache and the HTTP server (which depends on
it), and nothing else. Each part of the system fails and recovers
independently. Designing the shape of this tree is one of the main
architecture decisions in a BEAM application. You'll build a small one in
Chapter 17.

## Dynamic children: the factory supervisor

A static supervisor's children are fixed. For things that come and go, such
as one process per user session, per websocket connection, or per game,
use a **factory supervisor**, which starts children on demand from a template:

<span class="filename">Filename: src/sessions.gleam</span>

```gleam
{{#include ../../listings/ch15/supervision/src/sessions.gleam:sessions}}
```

<span class="caption">Listing 15-6: One actor per user, created on demand</span>

`factory.worker_child(start_session)` makes a factory whose template is
`start_session`. Each `factory.start_child(sessions, user)` calls the
template with that argument and supervises the result. Factory children are
`Transient` by default: a session that crashes is restarted; one that
finishes normally is left alone. (In a real application you'd give the
factory a name with `factory.named` and add it to your static supervision
tree with `factory.supervised`.)

## What "let it crash" does and doesn't mean

It doesn't mean "don't handle errors". Chapter 8's rule still holds:
**expected failures are values**. A user typing a bad email address gets a
`Result` and a helpful message, not a crash.

It means:

- **Don't write defensive code for situations you can't handle.** If the
  config is corrupt or an invariant is broken, there's no sensible local
  fix. Crash, and let a supervisor restart from a clean state.
- **Keep state you can't afford to lose outside the crashing process.**
  The fragile worker lost its count. Anything important belongs in a
  database, or in a simpler, more trusted process that the risky work
  doesn't touch.
- **Design the supervision tree so that failures are contained.** Put
  risky work in its own process, under a supervisor whose restart strategy
  matches the dependencies.

## Summary

- A supervisor starts child processes from child specifications and
  restarts them when they stop, according to its strategy (`OneForOne`,
  `OneForAll`, `RestForOne`) and each child's restart type
  (`Permanent`, `Transient`, `Temporary`).
- Restarted processes start from their initial state; named actors
  (`actor.named`) can be reached at the same name across restarts.
- Create names once, at startup.
- Too many restarts in too short a time make a supervisor crash too,
  escalating the failure up the tree.
- Factory supervisors start supervised children on demand.
- "Let it crash" is for unexpected failures; expected ones are still values.

## Exercises

```console
$ ./gleamings 15
```

Five exercises with a ready-made counter actor: start it under a name, write
its child specification, build a one-for-one supervisor and survive a crash,
make the counter `Transient` so a normal stop isn't restarted, and build a
factory of independent counters.

## Rate yourself

<div class="skill-check" data-skill="supervision"></div>

## Review

<details class="predict">
<summary>From Chapter 14: why should actors hide their message constructors behind functions?</summary>

So callers depend on a stable API instead of the message format, which can
then change freely. Opaque handles also stop callers from sending messages
the actor doesn't expect.

</details>

<details class="predict">
<summary>From Chapter 13: what is the difference between a link and a monitor?</summary>

A link is two-way: if either linked process crashes, the other is taken down
too (unless it traps exits). A monitor is one-way and non-fatal: the
watcher just receives a `ProcessDown` message when the watched process exits.

</details>

<details class="predict">
<summary>From Chapter 8: a user submits a form with an invalid date. Crash or <code>Result</code>?</summary>

`Result`. It's an expected failure with a useful response (tell the user what
to fix). Crashing is for bugs and broken invariants.

</details>
