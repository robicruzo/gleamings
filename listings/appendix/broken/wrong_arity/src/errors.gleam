import gleam/string

pub fn shout(text: String) -> String {
  string.append(string.uppercase(text))
}
