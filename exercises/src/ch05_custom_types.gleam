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
  todo as "5.1: case shape { Circle(radius:) -> ... Rectangle(..) -> ... Triangle(..) -> ... }"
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
  todo as "5.2: match both variants; the Celsius case returns the input unchanged"
}

pub type Person {
  Person(name: String, age: Int, email: String)
}

/// Exercise 5.3
/// Happy birthday! Return the person one year older, everything else the same.
/// Use the record update syntax: `Person(..person, age: ...)`.
///
pub fn birthday(person: Person) -> Person {
  todo as "5.3: Person(..person, age: person.age + 1)"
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
  todo as "5.4: case string.trim(input) { \"go \" <> direction -> ... }"
}

/// Exercise 5.5
/// Classify a body-mass index using guards:
///   below 18.5 -> "underweight", below 25.0 -> "normal",
///   below 30.0 -> "overweight", otherwise "obese"
///
pub fn classify_bmi(bmi: Float) -> String {
  todo as "5.5: case bmi { b if b <. 18.5 -> ... }"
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
  todo as "5.6: one case branch per variant"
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
  todo as "5.7: patterns like #(0, 0), #(_, 0), and a guard for the diagonal"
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
  todo as "5.8: Member(verified:, ..) -> verified"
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
  todo as "5.9: compute the area per variant, then float.round"
}
