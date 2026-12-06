# State That Survives Crashes

## The link store

The links live in an actor. Its types:

<span class="filename">Filename: src/linkly/links.gleam</span>

```gleam
{{#include ../../listings/ch17/linkly/src/linkly/links.gleam:types}}
```

<span class="caption">Listing 17-9: The store's public and private types</span>

The patterns from Chapter 14 are all here: an opaque handle (`Links`), an
opaque message type, and private state. `Message` has to be `pub` because it
appears in the public type `Name(Message)`, but making it `opaque` means no
other module can construct messages.

```gleam
{{#include ../../listings/ch17/linkly/src/linkly/links.gleam:start}}
```

<span class="caption">Listing 17-10: Starting the store, loading saved links in the initialiser</span>

Two things to notice:

- The **initialiser loads the saved links from disk.** When the supervisor
  restarts a crashed store, the new process runs this same initialiser, so
  it comes back with every link that had been saved.
- The actor is **named**, and `from_name` builds the handle from the *name*,
  not from a particular process. Handles keep working across restarts.

## Handling messages

```gleam
{{#include ../../listings/ch17/linkly/src/linkly/links.gleam:handle}}
```

<span class="caption">Listing 17-11: The store's message handler</span>

`Visit` looks up the link *and* increments its count in one message. If
instead the web layer did "look up, then send an update", two simultaneous
visits could both read `visits: 4` and both write `visits: 5`. That's a
classic lost-update race. Because the actor handles one message at a time,
doing it all in one message makes it atomic, with no locks.

The actual decisions are made by a pure function:

```gleam
{{#include ../../listings/ch17/linkly/src/linkly/links.gleam:create}}
```

<span class="caption">Listing 17-12: Validation and slug generation, as pure functions</span>

Chapter 2's "functional core, imperative shell" applies inside an actor
too: `handle_message` deals with messages and replies, and `create` decides
what should happen. The URL check uses string patterns with a guard, and
generated slugs count upwards in base 36 (`1`…`9`, `a`…`z`, `10`…),
skipping any that someone has already claimed as a custom slug.

## Persistence

```gleam
{{#include ../../listings/ch17/linkly/src/linkly/links.gleam:persistence}}
```

<span class="caption">Listing 17-13: Saving every change, and loading at startup</span>

The format is the simplest thing that works: one line per link, with
tab-separated fields. Every change rewrites the file. That's fine for
thousands of links, but not millions. A real service would use a database,
for which there are Gleam libraries for PostgreSQL (`pog`) and SQLite
(`sqlight`). The BEAM also has built-in storage (ETS tables in memory and
DETS on disk) that Erlang applications have used for decades.

`save` uses `let assert`: if the store can't write its file (the disk is
full, or permissions are wrong), carrying on would silently lose data.
Crashing is the honest response, and the supervisor will restart the store,
which will either recover or crash again until the supervisor escalates.

## Wiring it together

<span class="filename">Filename: src/linkly.gleam</span>

```gleam
{{#include ../../listings/ch17/linkly/src/linkly.gleam:all}}
```

<span class="caption">Listing 17-14: `main`: names, context, supervision tree, and server</span>

`main` creates the names once (Chapter 15's rule), builds the context from
them, and starts the supervision tree: the store, the limiter's own
sub-tree, and the mist web server, whose `mist.supervised` returns a child
specification like any other. Then the main process sleeps forever. Everything
happens in the supervised processes.

`wisp_mist.handler` adapts our `fn(Request, Context) -> Response` into what
mist expects. The capture `web.handle_request(_, context)` fixes the context
argument, leaving a function of just the request.

## Proving it survives

<span class="filename">Filename: test/linkly_test.gleam</span>

```gleam
{{#include ../../listings/ch17/linkly/test/linkly_test.gleam:survives_crash_test}}
```

<span class="caption">Listing 17-15: Kill the store; the supervisor brings it back with its data</span>

`process.kill` is the most brutal way to stop a process: no cleanup, no
chance to save anything, much like a crash. The test checks three things:
the supervisor started a *new* process (different pid), the same handle
reaches it (because it's named), and the data, including the visit count, is
all there (because the initialiser reloaded it).

Here's a real session against the running server:

```console
$ gleam run
Listening on http://127.0.0.1:8000
```

```text
$ curl -i -X POST localhost:8000/links -H "content-type: application/json" -d '{"url": "https://gleam.run"}'
HTTP/1.1 201 Created
content-type: application/json; charset=utf-8
content-length: 49

{"slug":"1","url":"https://gleam.run","visits":0}

$ curl -i localhost:8000/1
HTTP/1.1 303 See Other
location: https://gleam.run

You are being redirected: https://gleam.run

$ curl localhost:8000/links/1
{"slug":"1","url":"https://gleam.run","visits":1}

$ curl -X POST localhost:8000/links -H "content-type: application/json" -d '{"url": "gleam.run"}'
{"error":"invalid url"}
```

And the server's log, written by `wisp.log_request`:

```text
INFO 201 POST /links
INFO 303 GET /1
INFO 200 GET /links/1
INFO 422 POST /links
```
