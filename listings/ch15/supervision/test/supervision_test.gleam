import app
import fragile
import gleam/erlang/process
import gleam/otp/actor
import gleam/otp/static_supervisor as supervisor
import gleeunit
import sessions

pub fn main() -> Nil {
  gleeunit.main()
}

pub fn restart_test() {
  let name = process.new_name("restart_test_worker")
  let assert Ok(_) = app.start(name)
  let worker = process.named_subject(name)
  assert fragile.divide(worker, 4) == 25
  assert fragile.handled(worker) == 1
  fragile.divide_and_forget(worker, 0)
  process.sleep(50)
  assert fragile.handled(worker) == 0
  assert fragile.divide(worker, 50) == 2
}

// ANCHOR: give_up
pub fn supervisor_gives_up_test() {
  let name = process.new_name("give_up_test_worker")
  let parent =
    process.spawn_unlinked(fn() {
      let assert Ok(_) =
        supervisor.new(supervisor.OneForOne)
        |> supervisor.restart_tolerance(intensity: 2, period: 5)
        |> supervisor.add(fragile.supervised(name))
        |> supervisor.start
      process.sleep_forever()
    })
  let monitor = process.monitor(parent)
  process.sleep(20)

  // Three crashes within five seconds is one more than the tolerance allows.
  crash_worker(name)
  crash_worker(name)
  crash_worker(name)

  let selector =
    process.new_selector()
    |> process.select_specific_monitor(monitor, fn(down) { down })
  let assert Ok(process.ProcessDown(..)) =
    process.selector_receive(selector, within: 1000)
}

fn crash_worker(name: process.Name(fragile.Message)) -> Nil {
  fragile.divide_and_forget(process.named_subject(name), 0)
  process.sleep(20)
}

// ANCHOR_END: give_up

pub fn sessions_test() {
  let assert Ok(started) = sessions.start_factory()
  let factory = started.data
  let assert Ok(ana) = sessions.open(factory, "ana")
  let assert Ok(ben) = sessions.open(factory, "ben")
  actor.send(ana, sessions.Visit("/home"))
  actor.send(ana, sessions.Visit("/about"))
  actor.send(ben, sessions.Visit("/shop"))
  assert actor.call(ana, 1000, sessions.History)
    == ["ana visited:", "/about", "/home"]
  assert actor.call(ben, 1000, sessions.History) == ["ben visited:", "/shop"]
}
