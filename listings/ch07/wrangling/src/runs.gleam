//// A small running log, and the analyses from Chapter 7.

import gleam/dict.{type Dict}
import gleam/float
import gleam/int
import gleam/list
import gleam/option.{None, Some}
import gleam/order
import gleam/set
import gleam/string

// ANCHOR: data
pub type Terrain {
  Road
  Trail
  Track
}

pub type Run {
  Run(
    runner: String,
    day: Int,
    distance_km: Float,
    minutes: Int,
    terrain: Terrain,
  )
}

pub const log = [
  Run("ana", 1, 5.0, 26, Road),
  Run("ben", 1, 10.0, 58, Trail),
  Run("chi", 2, 3.0, 12, Track),
  Run("ana", 3, 12.0, 66, Trail),
  Run("ben", 4, 5.0, 24, Road),
  Run("chi", 4, 8.0, 41, Road),
  Run("ana", 6, 21.1, 118, Road),
  Run("dev", 6, 5.0, 35, Trail),
  Run("chi", 7, 10.0, 49, Trail),
]

// ANCHOR_END: data

// ANCHOR: pace
/// Minutes per kilometre.
pub fn pace(run: Run) -> Float {
  int.to_float(run.minutes) /. run.distance_km
}

// ANCHOR_END: pace

// ANCHOR: filter_map
pub fn long_runs(runs: List(Run)) -> List(String) {
  runs
  |> list.filter(fn(run) { run.distance_km >=. 10.0 })
  |> list.map(fn(run) { run.runner <> " on day " <> int.to_string(run.day) })
}

// ANCHOR_END: filter_map

// ANCHOR: sort
pub fn fastest_first(runs: List(Run)) -> List(Run) {
  list.sort(runs, by: fn(a, b) { float.compare(pace(a), pace(b)) })
}

pub fn by_runner_then_longest(runs: List(Run)) -> List(Run) {
  list.sort(runs, by: fn(a, b) {
    string.compare(a.runner, b.runner)
    |> order.break_tie(float.compare(b.distance_km, a.distance_km))
  })
}

// ANCHOR_END: sort

// ANCHOR: group
pub fn distance_by_runner(runs: List(Run)) -> Dict(String, Float) {
  runs
  |> list.group(by: fn(run) { run.runner })
  |> dict.map_values(fn(_runner, their_runs) {
    their_runs
    |> list.map(fn(run) { run.distance_km })
    |> float.sum
  })
}

// ANCHOR_END: group

// ANCHOR: count
pub fn count_by_terrain(runs: List(Run)) -> Dict(Terrain, Int) {
  list.fold(runs, dict.new(), fn(counts, run) {
    dict.upsert(counts, run.terrain, fn(existing) {
      case existing {
        Some(n) -> n + 1
        None -> 1
      }
    })
  })
}

// ANCHOR_END: count

// ANCHOR: top
pub fn leaderboard(runs: List(Run), top n: Int) -> List(#(String, Float)) {
  runs
  |> distance_by_runner
  |> dict.to_list
  |> list.sort(by: fn(a, b) { float.compare(b.1, a.1) })
  |> list.take(n)
}

// ANCHOR_END: top

// ANCHOR: sets
pub fn runners_on(runs: List(Run), terrain: Terrain) -> set.Set(String) {
  runs
  |> list.filter(fn(run) { run.terrain == terrain })
  |> list.map(fn(run) { run.runner })
  |> set.from_list
}

pub fn all_rounders(runs: List(Run)) -> List(String) {
  set.intersection(runners_on(runs, Road), runners_on(runs, Trail))
  |> set.to_list
  |> list.sort(string.compare)
}

// ANCHOR_END: sets

// ANCHOR: join
pub const clubs = [
  #("ana", "Harriers"),
  #("ben", "Harriers"),
  #("chi", "Striders"),
]

pub fn distance_by_club(runs: List(Run)) -> List(#(String, Float)) {
  let club_of = dict.from_list(clubs)
  runs
  |> list.map(fn(run) {
    let club = dict.get(club_of, run.runner) |> option.from_result
    #(option.unwrap(club, "Unattached"), run.distance_km)
  })
  |> list.group(by: fn(pair) { pair.0 })
  |> dict.map_values(fn(_club, pairs) {
    pairs |> list.map(fn(pair) { pair.1 }) |> float.sum
  })
  |> dict.to_list
  |> list.sort(by: fn(a, b) { string.compare(a.0, b.0) })
}

// ANCHOR_END: join

// ANCHOR: report
pub fn report(runs: List(Run)) -> String {
  let header =
    string.pad_end("runner", 8, " ") <> string.pad_start("km", 7, " ")
  let rows =
    leaderboard(runs, top: 10)
    |> list.map(fn(row) {
      let #(runner, km) = row
      string.pad_end(runner, 8, " ")
      <> string.pad_start(float.to_string(float.to_precision(km, 1)), 7, " ")
    })
  string.join([header, ..rows], "\n")
}
// ANCHOR_END: report
