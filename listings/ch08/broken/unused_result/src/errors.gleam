import gleam/int

pub fn double(text: String) -> Int {
  let number = int.parse(text)
  number * 2
}
