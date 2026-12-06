//// Converting between links and JSON.

import gleam/dynamic/decode
import gleam/json.{type Json}
import gleam/option.{type Option}
import linkly/links.{type Link}

// ANCHOR: encode
pub fn link_to_json(link: Link) -> Json {
  json.object([
    #("slug", json.string(link.slug)),
    #("url", json.string(link.url)),
    #("visits", json.int(link.visits)),
  ])
}

pub fn links_to_json(links: List(Link)) -> Json {
  json.object([#("links", json.array(links, link_to_json))])
}

pub fn error_json(message: String) -> String {
  json.object([#("error", json.string(message))])
  |> json.to_string
}

// ANCHOR_END: encode

// ANCHOR: decode
pub type NewLink {
  NewLink(url: String, slug: Option(String))
}

pub fn new_link_decoder() -> decode.Decoder(NewLink) {
  use url <- decode.field("url", decode.string)
  use slug <- decode.optional_field(
    "slug",
    option.None,
    decode.optional(decode.string),
  )
  decode.success(NewLink(url:, slug:))
}
// ANCHOR_END: decode
