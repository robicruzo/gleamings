import gleam/dict
import gleam/float
import gleam/list
import gleeunit
import runs.{Road, Track, Trail}

pub fn main() -> Nil {
  gleeunit.main()
}

fn round1(x: Float) -> Float {
  float.to_precision(x, 1)
}

pub fn pace_test() {
  let assert [first, ..] = runs.log
  assert runs.pace(first) == 5.2
}

pub fn long_runs_test() {
  assert runs.long_runs(runs.log)
    == ["ben on day 1", "ana on day 3", "ana on day 6", "chi on day 7"]
}

pub fn sort_test() {
  let assert [fastest, ..] = runs.fastest_first(runs.log)
  assert fastest.runner == "chi"
  assert fastest.day == 2
  assert runs.by_runner_then_longest(runs.log)
    |> list.map(fn(r) { #(r.runner, r.distance_km) })
    == [
      #("ana", 21.1),
      #("ana", 12.0),
      #("ana", 5.0),
      #("ben", 10.0),
      #("ben", 5.0),
      #("chi", 10.0),
      #("chi", 8.0),
      #("chi", 3.0),
      #("dev", 5.0),
    ]
}

pub fn group_test() {
  let totals = runs.distance_by_runner(runs.log)
  assert dict.get(totals, "ana") |> result_round == Ok(38.1)
  assert dict.get(totals, "ben") |> result_round == Ok(15.0)
  assert dict.size(totals) == 4
}

fn result_round(r: Result(Float, Nil)) -> Result(Float, Nil) {
  case r {
    Ok(x) -> Ok(round1(x))
    Error(e) -> Error(e)
  }
}

pub fn count_test() {
  let counts = runs.count_by_terrain(runs.log)
  assert dict.get(counts, Road) == Ok(4)
  assert dict.get(counts, Trail) == Ok(4)
  assert dict.get(counts, Track) == Ok(1)
}

pub fn leaderboard_test() {
  assert runs.leaderboard(runs.log, top: 2)
    |> list.map(fn(p) { #(p.0, round1(p.1)) })
    == [#("ana", 38.1), #("chi", 21.0)]
}

pub fn sets_test() {
  assert runs.all_rounders(runs.log) == ["ana", "ben", "chi"]
}

pub fn join_test() {
  assert runs.distance_by_club(runs.log)
    |> list.map(fn(p) { #(p.0, round1(p.1)) })
    == [#("Harriers", 53.1), #("Striders", 21.0), #("Unattached", 5.0)]
}
