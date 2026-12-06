//// Email addresses that are known to be valid.

import gleam/string

// ANCHOR: email
/// An email address that has passed validation.
///
/// The only way to get one is `parse`, so every `Email` in the program
/// is guaranteed to be valid.
pub opaque type Email {
  Email(address: String)
}

pub type EmailError {
  MissingAt
  EmptyPart
}

pub fn parse(text: String) -> Result(Email, EmailError) {
  let text = string.trim(text) |> string.lowercase
  case string.split_once(text, "@") {
    Error(Nil) -> Error(MissingAt)
    Ok(#("", _)) | Ok(#(_, "")) -> Error(EmptyPart)
    Ok(_) -> Ok(Email(text))
  }
}

pub fn to_string(email: Email) -> String {
  email.address
}

pub fn domain(email: Email) -> String {
  case string.split_once(email.address, "@") {
    Ok(#(_, domain)) -> domain
    Error(Nil) -> panic as "an Email always contains @"
  }
}
// ANCHOR_END: email
