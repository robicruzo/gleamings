import gleam/erlang/process

// ANCHOR: monitor
pub fn watch_a_crash() -> String {
  let pid =
    process.spawn_unlinked(fn() {
      process.sleep(10)
      panic as "something went badly wrong"
    })

  let monitor = process.monitor(pid)
  let selector =
    process.new_selector()
    |> process.select_specific_monitor(monitor, fn(down) { down })

  case process.selector_receive(selector, within: 1000) {
    Ok(process.ProcessDown(reason: process.Abnormal(_), ..)) ->
      "the worker crashed, but we're still running"
    Ok(process.ProcessDown(reason: process.Normal, ..)) ->
      "the worker finished normally"
    Ok(_) -> "the worker stopped for another reason"
    Error(Nil) -> "the worker is still running"
  }
}
// ANCHOR_END: monitor
