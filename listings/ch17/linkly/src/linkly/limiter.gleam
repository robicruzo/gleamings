//// Rate limiting with one small actor per client.
////
//// Each client gets a "bucket" actor that counts its requests in fixed
//// windows. A registry actor maps client ids to buckets and starts new ones
//// under a factory supervisor. Idle buckets stop themselves, and the
//// registry notices (it monitors them) and forgets them.

import gleam/dict.{type Dict}
import gleam/erlang/process.{type Name, type Pid, type Subject}
import gleam/otp/actor
import gleam/otp/factory_supervisor as factory
import gleam/otp/static_supervisor as supervisor
import gleam/otp/supervision

// ANCHOR: bucket
pub opaque type BucketMessage {
  Hit(reply_to: Subject(Bool))
  NewWindow
}

type Bucket {
  Bucket(self: Subject(BucketMessage), limit: Int, window: Int, hits: Int)
}

fn start_bucket(
  config: #(Int, Int),
) -> actor.StartResult(Subject(BucketMessage)) {
  let #(limit, window) = config
  actor.new_with_initialiser(1000, fn(self) {
    process.send_after(self, window, NewWindow)
    Bucket(self:, limit:, window:, hits: 0)
    |> actor.initialised
    |> actor.returning(self)
    |> Ok
  })
  |> actor.on_message(handle_bucket)
  |> actor.start
}

fn handle_bucket(
  bucket: Bucket,
  message: BucketMessage,
) -> actor.Next(Bucket, BucketMessage) {
  case message {
    Hit(reply_to:) -> {
      process.send(reply_to, bucket.hits < bucket.limit)
      actor.continue(Bucket(..bucket, hits: bucket.hits + 1))
    }
    // A whole window with no requests: this client has gone quiet.
    NewWindow if bucket.hits == 0 -> actor.stop()
    NewWindow -> {
      process.send_after(bucket.self, bucket.window, NewWindow)
      actor.continue(Bucket(..bucket, hits: 0))
    }
  }
}

// ANCHOR_END: bucket

// ANCHOR: registry
pub opaque type RegistryMessage {
  BucketFor(client: String, reply_to: Subject(Subject(BucketMessage)))
  BucketDown(process.Down)
}

type Registry {
  Registry(
    factory: factory.Supervisor(#(Int, Int), Subject(BucketMessage)),
    config: #(Int, Int),
    buckets: Dict(String, Subject(BucketMessage)),
    clients: Dict(Pid, String),
  )
}

fn start_registry(
  name: Name(RegistryMessage),
  factory_name: Name(factory.Message(#(Int, Int), Subject(BucketMessage))),
  config: #(Int, Int),
) -> actor.StartResult(Subject(RegistryMessage)) {
  actor.new_with_initialiser(1000, fn(self) {
    let selector =
      process.new_selector()
      |> process.select(self)
      |> process.select_monitors(BucketDown)
    let factory = factory.get_by_name(factory_name)
    Registry(factory:, config:, buckets: dict.new(), clients: dict.new())
    |> actor.initialised
    |> actor.selecting(selector)
    |> actor.returning(self)
    |> Ok
  })
  |> actor.named(name)
  |> actor.on_message(handle_registry)
  |> actor.start
}

fn handle_registry(
  registry: Registry,
  message: RegistryMessage,
) -> actor.Next(Registry, RegistryMessage) {
  case message {
    BucketFor(client:, reply_to:) ->
      case dict.get(registry.buckets, client) {
        Ok(bucket) -> {
          process.send(reply_to, bucket)
          actor.continue(registry)
        }
        Error(Nil) -> {
          let assert Ok(started) =
            factory.start_child(registry.factory, registry.config)
            as "a bucket should always start"
          process.monitor(started.pid)
          process.send(reply_to, started.data)
          actor.continue(
            Registry(
              ..registry,
              buckets: dict.insert(registry.buckets, client, started.data),
              clients: dict.insert(registry.clients, started.pid, client),
            ),
          )
        }
      }

    BucketDown(process.ProcessDown(pid:, ..)) ->
      case dict.get(registry.clients, pid) {
        Ok(client) ->
          actor.continue(
            Registry(
              ..registry,
              buckets: dict.delete(registry.buckets, client),
              clients: dict.delete(registry.clients, pid),
            ),
          )
        Error(Nil) -> actor.continue(registry)
      }

    BucketDown(process.PortDown(..)) -> actor.continue(registry)
  }
}

// ANCHOR_END: registry

// ANCHOR: supervised
pub type Names {
  Names(
    registry: Name(RegistryMessage),
    factory: Name(factory.Message(#(Int, Int), Subject(BucketMessage))),
  )
}

pub fn new_names() -> Names {
  Names(
    registry: process.new_name("limiter_registry"),
    factory: process.new_name("limiter_buckets"),
  )
}

/// The limiter's own little supervision tree: the bucket factory first,
/// then the registry that uses it. If the factory restarts, every bucket is
/// gone, so the registry is restarted too (RestForOne).
pub fn supervised(
  names: Names,
  limit limit: Int,
  per window: Int,
) -> supervision.ChildSpecification(supervisor.Supervisor) {
  let config = #(limit, window)
  supervisor.new(supervisor.RestForOne)
  |> supervisor.add(
    factory.worker_child(start_bucket)
    |> factory.named(names.factory)
    |> factory.supervised,
  )
  |> supervisor.add(
    supervision.worker(fn() {
      start_registry(names.registry, names.factory, config)
    }),
  )
  |> supervisor.supervised
}

// ANCHOR_END: supervised

// ANCHOR: api
pub opaque type Limiter {
  Limiter(registry: Subject(RegistryMessage))
}

pub fn from_names(names: Names) -> Limiter {
  Limiter(process.named_subject(names.registry))
}

/// Count a request from `client`, and say whether it's within the limit.
pub fn allow(limiter: Limiter, client: String) -> Bool {
  let bucket =
    actor.call(limiter.registry, waiting: 1000, sending: BucketFor(client, _))
  actor.call(bucket, waiting: 1000, sending: Hit)
}
// ANCHOR_END: api
