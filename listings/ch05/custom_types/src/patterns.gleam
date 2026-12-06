import gleam/int
import gleam/string

// ANCHOR: enum
pub type Weekday {
  Monday
  Tuesday
  Wednesday
  Thursday
  Friday
  Saturday
  Sunday
}

pub fn is_weekend(day: Weekday) -> Bool {
  case day {
    Saturday | Sunday -> True
    Monday | Tuesday | Wednesday | Thursday | Friday -> False
  }
}

// ANCHOR_END: enum

// ANCHOR: guards
pub fn classify(n: Int) -> String {
  case n {
    0 -> "zero"
    n if n < 0 -> "negative"
    n if n % 2 == 0 -> "positive and even"
    _ -> "positive and odd"
  }
}

// ANCHOR_END: guards

// ANCHOR: tuples
pub fn fizzbuzz(n: Int) -> String {
  case n % 3, n % 5 {
    0, 0 -> "FizzBuzz"
    0, _ -> "Fizz"
    _, 0 -> "Buzz"
    _, _ -> int.to_string(n)
  }
}

// ANCHOR_END: tuples

// ANCHOR: strings
pub fn greet(name: String) -> String {
  case name {
    "Dr. " <> surname -> "Good day, Doctor " <> surname
    "" -> "Hello, stranger"
    _ -> "Hi, " <> name
  }
}

// ANCHOR_END: strings

// ANCHOR: as
pub fn describe_coordinates(point: #(Int, Int)) -> String {
  case point {
    #(0, 0) -> "the origin"
    #(x, 0) as p | #(0, x) as p ->
      string.inspect(p) <> " is on an axis, " <> int.to_string(x) <> " away"
    #(x, y) -> "somewhere else: " <> int.to_string(x + y)
  }
}
// ANCHOR_END: as
