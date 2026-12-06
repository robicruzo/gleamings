import gleam/erlang/process

// ANCHOR: selector
pub type Event {
  Temperature(celsius: Float)
  Alarm(reason: String)
}

pub fn first_event() -> Result(Event, Nil) {
  let temperatures = process.new_subject()
  let alarms = process.new_subject()

  process.spawn(fn() {
    process.sleep(20)
    process.send(alarms, "smoke detected")
  })
  process.spawn(fn() {
    process.sleep(10)
    process.send(temperatures, 21.5)
  })

  let selector =
    process.new_selector()
    |> process.select_map(temperatures, Temperature)
    |> process.select_map(alarms, Alarm)

  process.selector_receive(selector, within: 1000)
}
// ANCHOR_END: selector
