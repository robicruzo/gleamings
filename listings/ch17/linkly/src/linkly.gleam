// ANCHOR: all
import gleam/erlang/process
import gleam/otp/static_supervisor as supervisor
import linkly/limiter
import linkly/links
import linkly/web
import mist
import wisp
import wisp/wisp_mist

pub fn main() -> Nil {
  wisp.configure_logger()

  // Names are created once, at startup (Chapter 15).
  let links_name = process.new_name("links")
  let limiter_names = limiter.new_names()

  let context =
    web.Context(
      links: links.from_name(links_name),
      limiter: limiter.from_names(limiter_names),
    )
  let handler = wisp_mist.handler(web.handle_request(_, context), secret())

  let assert Ok(_) =
    supervisor.new(supervisor.OneForOne)
    |> supervisor.add(links.supervised(links_name, "links.db"))
    |> supervisor.add(limiter.supervised(limiter_names, limit: 5, per: 1000))
    |> supervisor.add(mist.new(handler) |> mist.port(8000) |> mist.supervised)
    |> supervisor.start

  process.sleep_forever()
}

fn secret() -> String {
  // Used by wisp to sign cookies. A real deployment would read this from
  // the environment, so it stays the same across restarts.
  wisp.random_string(64)
}
// ANCHOR_END: all
