import gleam/erlang/process.{type Subject}
import gleam/otp/actor
import gleam/result

// ANCHOR: ticker
pub opaque type Ticker {
  Ticker(subject: Subject(Message))
}

type Message {
  Tick
  Stop
}

type State {
  State(self: Subject(Message), interval: Int, count: Int, report: Subject(Int))
}

/// Send 1, 2, 3, ... to `report`, one every `interval` milliseconds, until
/// stopped.
pub fn start(
  interval: Int,
  report: Subject(Int),
) -> Result(Ticker, actor.StartError) {
  actor.new_with_initialiser(1000, fn(self) {
    process.send_after(self, interval, Tick)
    State(self:, interval:, count: 0, report:)
    |> actor.initialised
    |> actor.returning(Ticker(self))
    |> Ok
  })
  |> actor.on_message(handle_message)
  |> actor.start
  |> result.map(fn(started) { started.data })
}

fn handle_message(
  state: State,
  message: Message,
) -> actor.Next(State, Message) {
  case message {
    Tick -> {
      let count = state.count + 1
      process.send(state.report, count)
      process.send_after(state.self, state.interval, Tick)
      actor.continue(State(..state, count:))
    }
    Stop -> actor.stop()
  }
}

pub fn stop(ticker: Ticker) -> Nil {
  process.send(ticker.subject, Stop)
}
// ANCHOR_END: ticker
