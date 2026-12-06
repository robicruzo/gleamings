# Project: A Concurrent Web Service

For the final project you'll build **linkly**, a link shortener with a JSON
API. Post it a long URL, and it gives you a short one. Visit the short one,
and it redirects you and counts the visit.

```console
$ curl -X POST localhost:8000/links -H "content-type: application/json" \
    -d '{"url": "https://gleam.run"}'
{"slug":"1","url":"https://gleam.run","visits":0}

$ curl -i localhost:8000/1
HTTP/1.1 303 See Other
location: https://gleam.run
```

That's a small app, but built the BEAM way it shows almost everything this
book has covered:

- every HTTP request is handled in **its own process** (the web server does
  this for you), so thousands of clients are served concurrently, and a
  request that crashes affects nobody else;
- the links live in an **actor** that serialises access to them, so there
  are no race conditions, and that persists to disk so that **its state
  survives crashes**;
- each client gets **its own rate-limiting actor**, started on demand by a
  factory supervisor and cleaned up automatically when the client goes
  quiet;
- the whole thing runs under a **supervision tree**, so any part that fails
  is restarted without taking down the rest;
- and it's all tested with **simulated requests**, without starting a server.

## The API

| Method and path | Does | Responses |
|-----------------|------|-----------|
| `POST /links` | create a short link from `{"url": ..., "slug"?: ...}` | 201 link, 400 bad JSON, 409 slug taken, 422 invalid URL or slug |
| `GET /links` | list every link | 200 `{"links": [...]}` |
| `GET /links/:slug` | show one link, with its visit count | 200 link, 404 |
| `DELETE /links/:slug` | delete a link | 204, 404 |
| `GET /:slug` | follow a short link | 303 redirect, 404 |
| anything, too often | | 429 `{"error": "slow down"}` |

## The architecture

```text
                  top-level supervisor (OneForOne)
       ┌───────────────────┬─────────────────────────┐
  links store        limiter supervisor          web server (mist)
  (actor, named,     (RestForOne)                │
   saves to disk)    ┌──────┴────────┐           ├─ request process
                  bucket factory   registry      ├─ request process
                     │             (actor,       └─ ...one per request
                  ├─ bucket         monitors
                  ├─ bucket         buckets)
                  └─ ...one per client
```

Request processes talk to the store and the limiter through **named
subjects**, so they keep working if either one is restarted.

## The tools

- [**wisp**](https://hexdocs.pm/wisp/) is a small web framework:
  request and response types, routing helpers, JSON and form handling,
  logging, and test helpers. It's built around ordinary functions and
  Chapter 8's `use`.
- [**mist**](https://hexdocs.pm/mist/) is the HTTP server underneath, written
  in Gleam. It starts a process per connection.
- [**gleam_json**](https://hexdocs.pm/gleam_json/) encodes and decodes JSON,
  with decoders from `gleam/dynamic/decode` in the standard library.
- **simplifile** (from Chapter 11) saves the links to disk.

```console
$ gleam new linkly
$ cd linkly
$ gleam add gleam_erlang gleam_otp gleam_http gleam_json wisp mist simplifile
```

The complete project is in `listings/ch17/linkly`. The next three sections
build it:

- [HTTP, Routing, and JSON](ch17-01-http-json.md)
- [State That Survives Crashes](ch17-02-state.md)
- [Rate Limiting with an Actor per Client](ch17-03-rate-limiting.md)
