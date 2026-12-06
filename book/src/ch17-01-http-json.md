# HTTP, Routing, and JSON

## A handler is a function

In wisp, a web application is a function from a `Request` to a `Response`.
That's all. There's no framework object, no decorators, and no global
router. Anything the handler needs (here, the link store and the rate
limiter) is passed in as an argument, by convention in a record called the
**context**:

<span class="filename">Filename: src/linkly/web.gleam</span>

```gleam
{{#include ../../listings/ch17/linkly/src/linkly/web.gleam:context}}
```

<span class="caption">Listing 17-1: The context: everything a request handler needs</span>

Passing dependencies explicitly is the functional replacement for
dependency-injection containers. It also makes testing trivial: a test
builds a context with whatever it likes and calls the handler.

## Routing with pattern matching

```gleam
{{#include ../../listings/ch17/linkly/src/linkly/web.gleam:handle_request}}
```

<span class="caption">Listing 17-2: The whole router</span>

The first four lines are **middleware**, written with `use` (Chapter 8).
Each one is a function that takes the rest of the handler as a callback:

- `wisp.log_request` calls the rest of the handler, then logs the method,
  path, and status of the response;
- `wisp.rescue_crashes` turns a crash anywhere in the handler into a 500
  response (and logs it), instead of dropping the connection;
- `wisp.handle_head` answers `HEAD` requests by running the `GET` route and
  dropping the body;
- `rate_limit` is ours, and it may return early with a 429 instead of
  calling the rest at all.

Then the routing is a single `case` on the method and the path split into
segments: `["links", slug]` matches `/links/anything` and binds `slug`. The
whole route table fits on one screen, it's exhaustive (the final `_, _`
handles everything else), and adding a route is one line. Notice that
`GET /:slug` comes *after* `GET /links`. Patterns are tried in order, so
`/links` itself never reaches the redirect route.

Writing middleware is just writing a function with a `next` callback:

```gleam
{{#include ../../listings/ch17/linkly/src/linkly/web.gleam:rate_limit}}
```

<span class="caption">Listing 17-3: Rate-limiting middleware</span>

(Real deployments would identify clients by IP address, or by API key. We
use an `x-client-id` header so the tests can pretend to be different
clients.)

## JSON out

Encoding is a matter of building a `Json` value from your data:

<span class="filename">Filename: src/linkly/codec.gleam</span>

```gleam
{{#include ../../listings/ch17/linkly/src/linkly/codec.gleam:encode}}
```

<span class="caption">Listing 17-4: Encoding links as JSON</span>

`json.object` takes a list of key/value pairs, `json.array` takes a list
and a function to encode each element, and `json.to_string` produces the
text. There's no reflection or magic serialisation: you say exactly what the
JSON looks like, and the compiler checks every field access.

## JSON in

Incoming JSON is untrusted, and decoding is where you check it:

```gleam
{{#include ../../listings/ch17/linkly/src/linkly/codec.gleam:decode}}
```

<span class="caption">Listing 17-5: A decoder for new-link requests</span>

A `Decoder(NewLink)` is a description of how to turn dynamically typed data
(parsed JSON of unknown shape) into a typed `NewLink`. It reads like the
signup validator from Chapter 8, and for the same reason: decoders use
`use` to chain steps that can fail. `decode.field` requires the field;
`decode.optional_field` supplies a default when it's missing. If decoding
fails, `decode.run` returns a list of `DecodeError`s saying what was
expected and where.

## The handlers

```gleam
{{#include ../../listings/ch17/linkly/src/linkly/web.gleam:handlers}}
```

<span class="caption">Listing 17-6: Each handler calls the store and turns the result into a response</span>

`wisp.require_json` is middleware too. It checks that the request says
`content-type: application/json` (otherwise 415), reads the body, and parses
it (otherwise 400), and only then calls our callback with the parsed data.

Look at `create_link`'s inner `case`. The store's `CreateError` type
(next section) has one variant per way creation can fail, so each maps to
exactly one HTTP status. Add a new kind of failure, and the compiler points
here and says "you haven't decided what status this is". That's Chapter 5
and Chapter 8 doing real work.

## Testing without a server

`wisp/simulate` builds fake requests and reads responses, so tests call
`handle_request` directly:

<span class="filename">Filename: test/linkly_test.gleam</span>

```gleam
{{#include ../../listings/ch17/linkly/test/linkly_test.gleam:setup}}
```

<span class="caption">Listing 17-7: A fresh context for each test</span>

```gleam
{{#include ../../listings/ch17/linkly/test/linkly_test.gleam:create_test}}
```

<span class="caption">Listing 17-8: Create a link, follow it, and check the visit was counted</span>

Each test starts its own store (with its own data file) and limiter, so
tests are independent and can run concurrently. The listing's test file also
covers custom slugs, validation errors, listing, deleting, wrong methods,
and the rate limiter.
