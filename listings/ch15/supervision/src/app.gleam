import fragile
import gleam/erlang/process.{type Name}
import gleam/otp/actor
import gleam/otp/static_supervisor.{type Supervisor} as supervisor

// ANCHOR: tree
pub fn start(
  worker_name: Name(fragile.Message),
) -> actor.StartResult(Supervisor) {
  supervisor.new(supervisor.OneForOne)
  |> supervisor.add(fragile.supervised(worker_name))
  |> supervisor.start
}
// ANCHOR_END: tree
