import ch15_supervision.{Crash, Finish, Get, Increment} as ex
import gleam/erlang/process
import gleam/otp/actor
import gleam/otp/factory_supervisor as factory
import gleam/otp/static_supervisor as supervisor

fn get(name) -> Int {
  actor.call(process.named_subject(name), 1000, Get)
}

pub fn ex01_start_counter_test() {
  let name = process.new_name("ex15_1")
  let assert Ok(_) = ex.start_counter(name)
  actor.send(process.named_subject(name), Increment)
  assert get(name) == 1
}

pub fn ex02_counter_child_test() {
  let name = process.new_name("ex15_2")
  let assert Ok(_) =
    supervisor.new(supervisor.OneForOne)
    |> supervisor.add(ex.counter_child(name))
    |> supervisor.start
  actor.send(process.named_subject(name), Increment)
  assert get(name) == 1
}

pub fn ex03_start_tree_test() {
  let name = process.new_name("ex15_3")
  let assert Ok(_) = ex.start_tree(name)
  actor.send(process.named_subject(name), Increment)
  actor.send(process.named_subject(name), Increment)
  assert get(name) == 2
  actor.send(process.named_subject(name), Crash)
  process.sleep(50)
  assert get(name) == 0
}

pub fn ex04_transient_counter_child_test() {
  let name = process.new_name("ex15_4")
  let assert Ok(_) =
    supervisor.new(supervisor.OneForOne)
    |> supervisor.add(ex.transient_counter_child(name))
    |> supervisor.start
  actor.send(process.named_subject(name), Increment)
  actor.send(process.named_subject(name), Crash)
  process.sleep(50)
  assert get(name) == 0
  actor.send(process.named_subject(name), Finish)
  process.sleep(50)
  assert process.named(name) == Error(Nil)
}

pub fn ex05_start_counter_factory_test() {
  let assert Ok(started) = ex.start_counter_factory()
  let assert Ok(a) = factory.start_child(started.data, Nil)
  let assert Ok(b) = factory.start_child(started.data, Nil)
  actor.send(a.data, Increment)
  actor.send(a.data, Increment)
  actor.send(b.data, Increment)
  assert actor.call(a.data, 1000, Get) == 2
  assert actor.call(b.data, 1000, Get) == 1
}
