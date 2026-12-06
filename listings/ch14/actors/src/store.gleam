//// A key-value store whose entries can expire.

import gleam/dict.{type Dict}
import gleam/erlang/process.{type Subject}
import gleam/list
import gleam/otp/actor
import gleam/result
import gleam/string

// ANCHOR: types
pub opaque type Store {
  Store(subject: Subject(Message))
}

type Message {
  Put(key: String, value: String)
  PutFor(key: String, value: String, milliseconds: Int)
  Get(key: String, reply_to: Subject(Result(String, Nil)))
  Delete(key: String)
  Keys(reply_to: Subject(List(String)))
  Expire(key: String, version: Int)
}

type State {
  State(self: Subject(Message), entries: Dict(String, Entry), version: Int)
}

type Entry {
  Entry(value: String, version: Int)
}

// ANCHOR_END: types

// ANCHOR: start
pub fn start() -> Result(Store, actor.StartError) {
  actor.new_with_initialiser(1000, fn(self) {
    State(self:, entries: dict.new(), version: 0)
    |> actor.initialised
    |> actor.returning(Store(self))
    |> Ok
  })
  |> actor.on_message(handle_message)
  |> actor.start
  |> result.map(fn(started) { started.data })
}

// ANCHOR_END: start

// ANCHOR: handle
fn handle_message(
  state: State,
  message: Message,
) -> actor.Next(State, Message) {
  case message {
    Put(key:, value:) -> actor.continue(insert(state, key, value))

    PutFor(key:, value:, milliseconds:) -> {
      let state = insert(state, key, value)
      process.send_after(state.self, milliseconds, Expire(key, state.version))
      actor.continue(state)
    }

    Get(key:, reply_to:) -> {
      let value = dict.get(state.entries, key) |> result.map(fn(e) { e.value })
      process.send(reply_to, value)
      actor.continue(state)
    }

    Delete(key:) ->
      actor.continue(State(..state, entries: dict.delete(state.entries, key)))

    Keys(reply_to:) -> {
      process.send(
        reply_to,
        dict.keys(state.entries) |> list.sort(string.compare),
      )
      actor.continue(state)
    }

    Expire(key:, version:) ->
      case dict.get(state.entries, key) {
        Ok(entry) if entry.version == version ->
          actor.continue(
            State(..state, entries: dict.delete(state.entries, key)),
          )
        _ -> actor.continue(state)
      }
  }
}

fn insert(state: State, key: String, value: String) -> State {
  let version = state.version + 1
  let entries = dict.insert(state.entries, key, Entry(value:, version:))
  State(..state, entries:, version:)
}

// ANCHOR_END: handle

// ANCHOR: api
pub fn put(store: Store, key: String, value: String) -> Nil {
  actor.send(store.subject, Put(key:, value:))
}

pub fn put_for(
  store: Store,
  key: String,
  value: String,
  milliseconds milliseconds: Int,
) -> Nil {
  actor.send(store.subject, PutFor(key:, value:, milliseconds:))
}

pub fn get(store: Store, key: String) -> Result(String, Nil) {
  actor.call(store.subject, waiting: 1000, sending: Get(key, _))
}

pub fn delete(store: Store, key: String) -> Nil {
  actor.send(store.subject, Delete(key))
}

pub fn keys(store: Store) -> List(String) {
  actor.call(store.subject, waiting: 1000, sending: Keys)
}
// ANCHOR_END: api
