# Concurrency Patterns

You now have the building blocks: processes, subjects, selectors, actors,
and supervisors. This chapter is a catalogue of patterns built from them,
the ones that come up again and again in real BEAM programs. Each one is
short, because the primitives do most of the work.

The code is in `listings/ch16/patterns`.

## Parallel map

The most common pattern: do the same independent work to many things at
once, and collect the results in order.

<span class="filename">Filename: src/parallel.gleam</span>

```gleam
{{#include ../../listings/ch16/patterns/src/parallel.gleam:map}}
```

<span class="caption">Listing 16-1: Parallel map, one process per item</span>

Each process tags its result with the item's index, and the collector sorts
by index at the end. This is **fan-out, fan-in**: spread work across many
processes, then gather the results in one place.

The BEAM runs one scheduler per CPU core, so CPU-heavy work really does run
in parallel. For work that mostly *waits* (HTTP requests, database queries,
file reads), you can usefully run far more processes than you have cores.

## Bounded parallelism

One process per item is fine for a thousand items. For a million HTTP
requests, it would open a million connections at once, and the server on the
other end would not be pleased. **Bounding** concurrency means at most *N*
things in flight at a time:

```gleam
{{#include ../../listings/ch16/patterns/src/parallel.gleam:bounded}}
```

<span class="caption">Listing 16-2: At most `workers` processes, each handling a share of the items</span>

This version deals the items out round-robin into `workers` shares and runs
one process per share. It's simple, but if some items take much longer than
others, one share can finish late while the other workers sit idle. The fix
is a **work queue**, where each worker takes the next item when it finishes
its current one. You'll build that version in this chapter's exercises.

## Map-reduce

Combine a parallel map with a fold and you get **map-reduce**: process
pieces independently, then merge the partial results. Here's Chapter 7's
word count, over many documents at once:

<span class="filename">Filename: src/wordcount.gleam</span>

```gleam
{{#include ../../listings/ch16/patterns/src/wordcount.gleam:wordcount}}
```

<span class="caption">Listing 16-3: Parallel word count</span>

Notice that `count_words` is exactly the pure function you'd write for one
document. Concurrency is added *around* pure code, not mixed into it. This
is where the functional style pays off: pure functions are automatically
safe to run in parallel, because they share nothing and change nothing.
`dict.combine` merges two dicts, using the function you give it to combine
values for keys that appear in both.

## Gathering with a deadline

Sometimes you'd rather have *some* results on time than *all* results late.
A search page might query five backends and show whatever comes back within
200ms. Selectors make this easy: race the results against a deadline
message.

<span class="filename">Filename: src/deadline.gleam</span>

```gleam
{{#include ../../listings/ch16/patterns/src/deadline.gleam:gather}}
```

<span class="caption">Listing 16-4: Collect results until a deadline message arrives</span>

`process.send_after` schedules the deadline as an ordinary message. The
selector merges two kinds of message into one type, `Event`: either a
finished result, or `TimeUp`. The loop takes results until either all tasks
have reported or the deadline arrives. No clocks, no polling, no
cancellation tokens. The slow tasks are started with `spawn_unlinked`, so
when we stop waiting for them, they finish (or crash) on their own without
affecting us.

## Pipelines of processes

When work happens in stages (parse, then enrich, then store), each stage
can be its own process, passing results to the next:

<span class="filename">Filename: src/pipeline.gleam</span>

```gleam
{{#include ../../listings/ch16/patterns/src/pipeline.gleam:stage}}
```

<span class="caption">Listing 16-5: A generic pipeline stage</span>

```gleam
{{#include ../../listings/ch16/patterns/src/pipeline.gleam:run}}
```

<span class="caption">Listing 16-6: Three stages wired together</span>

The stages are built from the end backwards, because each stage needs to
know where to send its output. All three stages work *at the same time*:
while the third is formatting item 1, the second can be squaring item 2 and
the first doubling item 3. The `Done` message flows through the pipeline
after the last item, telling each stage to stop.

One caveat: if the first stage is much faster than the last, messages pile
up in the slow stage's mailbox. Production pipelines add **backpressure**,
where downstream stages tell upstream ones how much they're ready to accept.
For anything serious, look at libraries rather than hand-rolling it.

## Periodic work

An actor that sends itself a message after a delay, every time it handles
one, does something periodically:

<span class="filename">Filename: src/ticker.gleam</span>

```gleam
{{#include ../../listings/ch16/patterns/src/ticker.gleam:ticker}}
```

<span class="caption">Listing 16-7: A ticker that reports every `interval` milliseconds</span>

The initialiser schedules the first `Tick`, and each `Tick` schedules the
next. Cleanup jobs, metrics reporting, heartbeats, and cache expiry are all
built this way. Because each tick is scheduled *after* the previous one is
handled, a slow tick delays the next one instead of causing a pile-up.

## Running everything

```text
{{#include ../../listings/ch16/patterns/output.txt}}
```

## Choosing a pattern

| You want to... | Reach for |
|----------------|-----------|
| do independent work on many items | parallel map |
| ...without overwhelming something | bounded map or a worker pool |
| combine partial results | map-reduce with a fold |
| answer on time, with whatever is ready | gather with a `send_after` deadline |
| take the fastest of several equivalent sources | race / first successful result |
| process a stream in stages | a pipeline of processes |
| do something every N milliseconds | an actor that reschedules itself |
| share state between processes | an actor (Chapter 14) |
| keep any of these running through failures | supervisors (Chapter 15) |

## Summary

- Fan-out/fan-in: spawn per item, tag results with an index, collect and
  sort.
- Bound concurrency with shares or, better, a shared work queue.
- Keep the work itself pure; wrap concurrency around it.
- `send_after` plus a selector gives deadlines without clocks.
- Pipelines connect processes through subjects; mind the backpressure.
- Self-rescheduling actors do periodic work.

## Exercises

```console
$ ./gleamings 16
```

Four exercises: the first successful result from several concurrent tasks,
a parallel word count, a cancellable delayed action (the core of debouncing),
and a worker pool that pulls jobs from a queue. The pool test checks that
exactly four distinct worker processes did the work.

## Rate yourself

<div class="skill-check" data-skill="concurrency"></div>

## Review

<details class="predict">
<summary>From Chapter 15: a supervised actor is restarted after a crash. What happens to its state?</summary>

It's lost. The new process starts from its initial state. Anything that must
survive crashes belongs somewhere else (a database, or a simpler, more trusted
process).

</details>

<details class="predict">
<summary>From Chapter 14: why can an actor be a bottleneck, and what's the usual fix?</summary>

It handles one message at a time, so all its callers queue up behind each
other. Split the state across several actors (one per user, per key range,
or per room), so different parts can be handled in parallel.

</details>

<details class="predict">
<summary>From Chapter 7: what does <code>dict.combine(a, b, f)</code> do with a key that appears in both dicts?</summary>

It keeps one entry for that key, with the value `f(value_in_a, value_in_b)`.
Keys in only one dict are kept as they are.

</details>
