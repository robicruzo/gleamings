# Rate Limiting with an Actor per Client

Any public API needs to stop one client from hogging it. The usual answer is
a **rate limit**: each client gets at most *N* requests per time window.

In most languages you'd implement this with a shared dictionary of
counters, protected by a lock, plus a background thread to reset them, and
you'd have to think hard about what happens when two requests from one
client arrive at the same moment. On the BEAM there's a more natural design:
**give every client its own tiny actor.** Each actor counts only its own
client's requests, so there's no shared state at all, and a hundred
thousand clients means a hundred thousand actors, which the BEAM handles
easily.

## A bucket per client

<span class="filename">Filename: src/linkly/limiter.gleam</span>

```gleam
{{#include ../../listings/ch17/linkly/src/linkly/limiter.gleam:bucket}}
```

<span class="caption">Listing 17-16: A bucket actor counts one client's requests per window</span>

Each bucket uses the self-rescheduling pattern from Chapter 16: the
initialiser schedules the first `NewWindow`, and every `NewWindow` resets
the count and schedules the next. A `Hit` replies whether this request is
within the limit and counts it.

Look at the guarded `NewWindow` branch: if a whole window passed with no
requests, the client has gone quiet, and the bucket **stops itself**. That's
how memory is reclaimed, with no sweeper process and no cleanup code
elsewhere. The bucket simply decides it's no longer needed.

## The registry

Someone has to know which bucket belongs to which client, start buckets for
new clients, and forget buckets that have stopped:

```gleam
{{#include ../../listings/ch17/linkly/src/linkly/limiter.gleam:registry}}
```

<span class="caption">Listing 17-17: The registry: a map from clients to buckets, kept accurate with monitors</span>

The new technique here is **an actor with a custom selector**. Besides its
own subject, the registry wants to receive `Down` messages from the buckets
it monitors. In the initialiser, it builds a selector that accepts both
(`process.select(self)` for its normal messages, and `process.select_monitors`
for every monitor's `Down` message, wrapped in `BucketDown`) and installs it
with `actor.selecting`.

When a new client arrives, the registry asks the factory supervisor to
start a bucket, **monitors** it, and records it under both the client's id
and the bucket's pid. When a bucket stops (idle, or crashed), the `Down`
message arrives, and the registry looks the pid up and forgets that client.
The next request from them simply gets a fresh bucket.

Notice what the registry does *not* do: count requests. It hands out a
bucket's subject, and the request process then talks to the bucket
directly:

```gleam
{{#include ../../listings/ch17/linkly/src/linkly/limiter.gleam:api}}
```

<span class="caption">Listing 17-18: Asking the registry for the bucket, then asking the bucket</span>

So the registry is touched once per request for a quick lookup, and the
actual counting is spread across all the bucket actors, on all CPU cores.

## The limiter's own supervision tree

```gleam
{{#include ../../listings/ch17/linkly/src/linkly/limiter.gleam:supervised}}
```

<span class="caption">Listing 17-19: A sub-tree: the bucket factory, then the registry (RestForOne)</span>

The limiter is its own little subsystem with its own supervisor, nested
inside the application's tree. It uses `RestForOne` because the registry
depends on the factory. If the factory crashes, every bucket dies with it,
and the registry's map would be full of dead buckets, so the registry is
restarted too, with an empty map. If only the registry crashes, the factory
and its buckets are left alone (the orphaned buckets go idle and stop
themselves within a window).

## Testing the limits

<span class="filename">Filename: test/linkly_test.gleam</span>

```gleam
{{#include ../../listings/ch17/linkly/test/linkly_test.gleam:rate_limit_test}}
```

<span class="caption">Listing 17-20: Three requests allowed, the fourth refused, other clients unaffected</span>

And against the real server, which allows 5 requests per second:

```console
$ for i in 1 2 3 4 5 6; do curl -s -o /dev/null -w "%{http_code} " localhost:8000/; done
200 200 200 200 200 429
```

## What you built

Step back and look at what's running when linkly serves traffic:

- a process per HTTP connection, scheduled fairly across every CPU core;
- one store actor that serialises access to the links, so visit counts are
  never lost to races, and that rebuilds itself from disk after a crash;
- one bucket actor per active client, created on demand and stopping
  themselves when idle;
- a registry that keeps track of them with monitors;
- three levels of supervisors, each with a restart strategy that matches
  the dependencies between its children;
- and roughly 650 lines of Gleam (comments included), nearly all of it either pure or a short
  actor handler, with tests that run without a network.

There are no locks, no thread pools, no `try`/`except` blocks, and no
mutable variables anywhere in it.

## Challenges

1. **A race to think about.** The registry hands out a bucket's subject.
   What happens if that bucket stops itself (idle) in the instant before the
   request's `Hit` arrives? What does the client see? How would you fix it?
   (Hint: one option involves `process.call`'s behaviour when the callee
   dies; another changes who decides that a bucket is idle.)
2. **A token bucket.** Fixed windows allow bursts at window boundaries (5 at
   the end of one window, 5 at the start of the next). Change the bucket to
   a token bucket that refills gradually.
3. **Statistics.** Add `GET /stats` returning the number of links, total
   visits, and the number of active rate-limit buckets.
4. **Expiring links.** Let `POST /links` take an optional `"ttl"` in seconds,
   and have the store delete expired links using `send_after`, as the
   Chapter 14 store did.
5. **Deploy it.** `gleam export erlang-shipment` and run it on a server, or
   build a container image. The BEAM was made for long-running services.

## Exercises

```console
$ ./gleamings 17
```

Five exercises with `wisp` and `wisp/simulate`: a health check, query
parameters, a JSON decoder with an optional field, a JSON encoder, and a
small router with path parameters and a JSON POST.

## Rate yourself

<div class="skill-check" data-skill="web"></div>
<div class="skill-check" data-skill="actors"></div>
<div class="skill-check" data-skill="supervision"></div>

## Review

<details class="predict">
<summary>From Chapter 16: what's the self-rescheduling pattern, and where does linkly use it?</summary>

An actor that handles a timer message by doing its periodic work and then
scheduling the next timer message to itself with `send_after`. Each rate
limit bucket uses it to start a new window.

</details>

<details class="predict">
<summary>From Chapter 15: why does the link store use a name, and why are names created in <code>main</code>?</summary>

A restarted actor is a new process with a new subject. The name stays the
same, so handles built from it keep working. Names are created once at
startup because each `new_name` call creates an atom, and atoms are never
garbage collected.

</details>

<details class="predict">
<summary>From Chapter 8: <code>use &lt;- wisp.log_request(request)</code>. Which function receives the callback, and what's in it?</summary>

`wisp.log_request`, as its last argument. The callback is the rest of the
handler, everything after that line, so `log_request` can run it and then
log the response it produced.

</details>
