//// The Gleamings exercise runner.
////
//// Run it through the `gleamings` script at the root of the repository:
////
////     ./gleamings            progress for every chapter, then your next exercise
////     ./gleamings 3          every exercise in chapter 3, in detail
////     ./gleamings list       progress only
////
//// It is ordinary Gleam (plus a little Erlang in gleamings_ffi.erl), so once you
//// reach chapter 8 you will be able to read all of it.

import argv
import gleam/int
import gleam/io
import gleam/list
import gleam/result
import gleam/string

pub type Failure {
  Failure(kind: String, message: String, details: List(#(String, String)))
}

type Outcome {
  Outcome(module: String, function: String, result: Result(Nil, Failure))
}

@external(erlang, "gleamings_ffi", "test_modules")
fn test_modules() -> List(String)

@external(erlang, "gleamings_ffi", "tests_in")
fn tests_in(module: String) -> List(String)

@external(erlang, "gleamings_ffi", "run_test")
fn run_test(module: String, function: String) -> Result(Nil, Failure)

@external(erlang, "gleamings_ffi", "quiet_logger")
fn quiet_logger() -> Nil

pub fn main() -> Nil {
  quiet_logger()
  case argv.load().arguments {
    [] -> overview(show_next: True)
    ["list"] -> overview(show_next: False)
    [chapter] -> chapter_detail(chapter)
    _ -> io.println("Usage: ./gleamings [list | <chapter number>]")
  }
}

// ---------------------------------------------------------------------------
// Running
// ---------------------------------------------------------------------------

fn run_module(module: String) -> List(Outcome) {
  tests_in(module)
  |> list.map(fn(function) {
    Outcome(module:, function:, result: run_test(module, function))
  })
}

fn passed(outcomes: List(Outcome)) -> Int {
  list.count(outcomes, fn(o) { result.is_ok(o.result) })
}

// ---------------------------------------------------------------------------
// Reports
// ---------------------------------------------------------------------------

fn overview(show_next show_next: Bool) -> Nil {
  let results =
    test_modules()
    |> list.map(fn(module) { #(module, run_module(module)) })

  io.println("")
  io.println(bold("Gleamings progress"))
  io.println("")
  list.each(results, fn(pair) {
    let #(module, outcomes) = pair
    let done = passed(outcomes)
    let total = list.length(outcomes)
    let mark = case done == total {
      True -> green(" ✓")
      False -> ""
    }
    io.println(
      "  "
      <> string.pad_end(chapter_label(module), 28, " ")
      <> bar(done, total, 12)
      <> "  "
      <> string.pad_start(int.to_string(done), 2, " ")
      <> "/"
      <> int.to_string(total)
      <> mark,
    )
  })

  let all = list.flat_map(results, fn(pair) { pair.1 })
  let done = passed(all)
  let total = list.length(all)
  io.println("")
  io.println(
    "  "
    <> string.pad_end("Overall", 28, " ")
    <> bar(done, total, 12)
    <> "  "
    <> int.to_string(done)
    <> "/"
    <> int.to_string(total)
    <> " ("
    <> int.to_string(percent(done, total))
    <> "%)",
  )
  io.println("")

  case show_next, list.find(all, fn(o) { result.is_error(o.result) }) {
    False, _ -> Nil
    True, Error(Nil) -> {
      io.println(green("Every exercise passes. You did it! 🎉"))
      io.println("Now go build something on the BEAM.")
    }
    True, Ok(outcome) -> {
      io.println(bold("Next up:"))
      print_outcome(outcome)
      io.println("")
      io.println(dim(
        "Edit the file, save, and run ./gleamings again. "
        <> "Run ./gleamings "
        <> int.to_string(chapter_number(outcome.module))
        <> " to see the whole chapter.",
      ))
    }
  }
}

fn chapter_detail(chapter: String) -> Nil {
  let wanted = case int.parse(chapter) {
    Ok(n) -> n
    Error(Nil) -> -1
  }
  let modules =
    test_modules()
    |> list.filter(fn(module) { chapter_number(module) == wanted })

  case modules {
    [] -> io.println("No exercises found for chapter " <> chapter <> ".")
    _ ->
      list.each(modules, fn(module) {
        let outcomes = run_module(module)
        io.println("")
        io.println(
          bold(chapter_label(module))
          <> "  "
          <> int.to_string(passed(outcomes))
          <> "/"
          <> int.to_string(list.length(outcomes)),
        )
        io.println(dim("  edit: exercises/src/" <> source_module(module)))
        io.println("")
        list.each(outcomes, print_outcome)
      })
  }
}

fn print_outcome(outcome: Outcome) -> Nil {
  let name = exercise_name(outcome.module, outcome.function)
  case outcome.result {
    Ok(Nil) -> io.println("  " <> green("✓ ") <> name)
    Error(failure) -> {
      io.println(
        "  "
        <> red("✗ ")
        <> name
        <> dim("   (src/" <> source_module(outcome.module) <> ")"),
      )
      io.println("      " <> describe_kind(failure))
      list.each(failure.details, fn(detail) {
        let #(label, value) = detail
        case label {
          "line" -> Nil
          _ ->
            io.println(
              "      " <> dim(string.pad_start(label, 8, " ") <> ": ") <> value,
            )
        }
      })
    }
  }
}

fn describe_kind(failure: Failure) -> String {
  case failure.kind {
    "todo" -> yellow("not written yet: ") <> failure.message
    "assert" -> red("a check failed") <> line_suffix(failure)
    "let_assert" ->
      red("a `let assert` pattern did not match") <> line_suffix(failure)
    "panic" -> red("panicked: ") <> failure.message
    "timeout" -> red("timed out: ") <> failure.message
    _ -> red("crashed: ") <> failure.message
  }
}

fn line_suffix(failure: Failure) -> String {
  case list.key_find(failure.details, "line") {
    Ok(line) -> dim(" (test line " <> line <> ")")
    Error(Nil) -> ""
  }
}

// ---------------------------------------------------------------------------
// Names
// ---------------------------------------------------------------------------

/// "ch03_values_test" -> 3
fn chapter_number(module: String) -> Int {
  module
  |> string.drop_start(2)
  |> string.slice(0, 2)
  |> int.parse
  |> result.unwrap(-1)
}

/// "ch03_values_test" -> "ch03_values.gleam"
fn source_module(module: String) -> String {
  string.remove_suffix(module, "_test") <> ".gleam"
}

/// "ch03_values_test" -> "Ch 3 · values"
fn chapter_label(module: String) -> String {
  let topic =
    module
    |> string.remove_suffix("_test")
    |> string.drop_start(5)
    |> string.replace("_", " ")
  "Ch " <> int.to_string(chapter_number(module)) <> " · " <> topic
}

/// ("ch03_values_test", "ex02_describe_test") -> "3.2 describe"
fn exercise_name(module: String, function: String) -> String {
  let without_suffix = string.remove_suffix(function, "_test")
  let number =
    without_suffix
    |> string.drop_start(2)
    |> string.slice(0, 2)
    |> int.parse
    |> result.unwrap(0)
  let name =
    without_suffix
    |> string.drop_start(5)
  int.to_string(chapter_number(module))
  <> "."
  <> int.to_string(number)
  <> " "
  <> name
}

// ---------------------------------------------------------------------------
// Pretty printing
// ---------------------------------------------------------------------------

fn bar(done: Int, total: Int, width: Int) -> String {
  let filled = case total {
    0 -> 0
    _ -> done * width / total
  }
  green(string.repeat("█", filled)) <> dim(string.repeat("░", width - filled))
}

fn percent(done: Int, total: Int) -> Int {
  case total {
    0 -> 0
    _ -> done * 100 / total
  }
}

fn bold(text: String) -> String {
  "\u{1b}[1m" <> text <> "\u{1b}[0m"
}

fn dim(text: String) -> String {
  "\u{1b}[2m" <> text <> "\u{1b}[0m"
}

fn green(text: String) -> String {
  "\u{1b}[32m" <> text <> "\u{1b}[0m"
}

fn red(text: String) -> String {
  "\u{1b}[31m" <> text <> "\u{1b}[0m"
}

fn yellow(text: String) -> String {
  "\u{1b}[33m" <> text <> "\u{1b}[0m"
}
