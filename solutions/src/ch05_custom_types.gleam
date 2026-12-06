//// Chapter 5 exercises: Custom Types and Pattern Matching
////
//// The types are defined for you. Your job is the functions.

import gleam/float
import gleam/string

pub type Shape {
  Circle(radius: Float)
  Rectangle(width: Float, height: Float)
  Triangle(a: Float, b: Float, c: Float)
}

/// Exercise 5.1
/// The perimeter of a shape. Use 3.14159 for pi.
///
///     perimeter(Rectangle(2.0, 3.0)) == 10.0
///
pub fn perimeter(shape: Shape) -> Float {
  // SOLUTION 5.1: case shape { Circle(radius:) -> ... Rectangle(..) -> ... Triangle(..) -> ... }
  case shape {
    Circle(radius:) -> 2.0 *. 3.14159 *. radius
    Rectangle(width:, height:) -> 2.0 *. { width +. height }
    Triangle(a:, b:, c:) -> a +. b +. c
  }
  // END
}

pub type Temperature {
  Celsius(Float)
  Fahrenheit(Float)
}

/// Exercise 5.2
/// Convert any temperature to Celsius. C = (F - 32) × 5/9
///
///     to_celsius(Fahrenheit(212.0)) == Celsius(100.0)
///     to_celsius(Celsius(20.0)) == Celsius(20.0)
///
pub fn to_celsius(temperature: Temperature) -> Temperature {
  // SOLUTION 5.2: match both variants; the Celsius case returns the input unchanged
  case temperature {
    Celsius(_) -> temperature
    Fahrenheit(f) -> Celsius({ f -. 32.0 } *. 5.0 /. 9.0)
  }
  // END
}

pub type Person {
  Person(name: String, age: Int, email: String)
}

/// Exercise 5.3
/// Happy birthday! Return the person one year older, everything else the same.
/// Use the record update syntax: `Person(..person, age: ...)`.
///
pub fn birthday(person: Person) -> Person {
  // SOLUTION 5.3: Person(..person, age: person.age + 1)
  Person(..person, age: person.age + 1)
  // END
}

pub type Command {
  Go(direction: String)
  Take(item: String)
  Look
  Quit
  Unknown(input: String)
}

/// Exercise 5.4
/// Parse a line typed into a text adventure.
///
///     parse_command("go north") == Go("north")
///     parse_command("take lamp") == Take("lamp")
///     parse_command("look") == Look
///     parse_command("quit") == Quit      // "q" also quits
///     parse_command("dance") == Unknown("dance")
///
/// Trim the input first. Hint: string prefix patterns: `"go " <> direction`
///
pub fn parse_command(input: String) -> Command {
  // SOLUTION 5.4: case string.trim(input) { "go " <> direction -> ... }
  case string.trim(input) {
    "go " <> direction -> Go(direction)
    "take " <> item -> Take(item)
    "look" -> Look
    "quit" | "q" -> Quit
    other -> Unknown(other)
  }
  // END
}

/// Exercise 5.5
/// Classify a body-mass index using guards:
///   below 18.5 -> "underweight", below 25.0 -> "normal",
///   below 30.0 -> "overweight", otherwise "obese"
///
pub fn classify_bmi(bmi: Float) -> String {
  // SOLUTION 5.5: case bmi { b if b <. 18.5 -> ... }
  case bmi {
    b if b <. 18.5 -> "underweight"
    b if b <. 25.0 -> "normal"
    b if b <. 30.0 -> "overweight"
    _ -> "obese"
  }
  // END
}

pub type Light {
  Red
  RedAmber
  Green
  Amber
}

/// Exercise 5.6
/// The next state of a (British) traffic light:
/// Red -> RedAmber -> Green -> Amber -> Red
///
pub fn next_light(light: Light) -> Light {
  // SOLUTION 5.6: one case branch per variant
  case light {
    Red -> RedAmber
    RedAmber -> Green
    Green -> Amber
    Amber -> Red
  }
  // END
}

/// Exercise 5.7
/// Describe where a point is. Match on the tuple directly.
///
///     locate(#(0, 0)) == "origin"
///     locate(#(3, 0)) == "x-axis"
///     locate(#(0, -2)) == "y-axis"
///     locate(#(1, 1)) == "diagonal"
///     locate(#(4, 7)) == "elsewhere"
///
pub fn locate(point: #(Int, Int)) -> String {
  // SOLUTION 5.7: patterns like #(0, 0), #(_, 0), and a guard for the diagonal
  case point {
    #(0, 0) -> "origin"
    #(_, 0) -> "x-axis"
    #(0, _) -> "y-axis"
    #(x, y) if x == y -> "diagonal"
    _ -> "elsewhere"
  }
  // END
}

pub type Account {
  Guest
  Member(name: String, verified: Bool)
  Admin(name: String)
}

/// Exercise 5.8
/// Can this account post comments? Guests can't, admins can, and members
/// can only if they are verified.
///
pub fn can_comment(account: Account) -> Bool {
  // SOLUTION 5.8: Member(verified:, ..) -> verified
  case account {
    Guest -> False
    Member(verified:, ..) -> verified
    Admin(..) -> True
  }
  // END
}

/// Exercise 5.9
/// Round a shape's area to the nearest whole number.
/// Use 3.14159 for pi and Heron's formula for triangles:
///   s = (a + b + c) / 2, area = sqrt(s(s-a)(s-b)(s-c))
///
/// `float.square_root` returns a Result; for a valid triangle it is Ok.
/// If the triangle is impossible (the square root fails), return 0.
///
pub fn rounded_area(shape: Shape) -> Int {
  // SOLUTION 5.9: compute the area per variant, then float.round
  let area = case shape {
    Circle(radius:) -> 3.14159 *. radius *. radius
    Rectangle(width:, height:) -> width *. height
    Triangle(a:, b:, c:) -> {
      let s = { a +. b +. c } /. 2.0
      case float.square_root(s *. { s -. a } *. { s -. b } *. { s -. c }) {
        Ok(area) -> area
        Error(Nil) -> 0.0
      }
    }
  }
  float.round(area)
  // END
}
