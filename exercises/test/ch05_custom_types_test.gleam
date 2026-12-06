import ch05_custom_types.{
  Admin, Amber, Celsius, Circle, Fahrenheit, Go, Green, Guest, Look, Member,
  Person, Quit, Rectangle, Red, RedAmber, Take, Triangle, Unknown,
} as ex
import gleam/float

pub fn ex01_perimeter_test() {
  assert ex.perimeter(Rectangle(2.0, 3.0)) == 10.0
  assert ex.perimeter(Triangle(3.0, 4.0, 5.0)) == 12.0
  assert float.round(ex.perimeter(Circle(1.0)) *. 1000.0) == 6283
}

pub fn ex02_to_celsius_test() {
  assert ex.to_celsius(Fahrenheit(212.0)) == Celsius(100.0)
  assert ex.to_celsius(Fahrenheit(32.0)) == Celsius(0.0)
  assert ex.to_celsius(Celsius(20.0)) == Celsius(20.0)
}

pub fn ex03_birthday_test() {
  let ada = Person(name: "Ada", age: 36, email: "ada@example.com")
  assert ex.birthday(ada) == Person(..ada, age: 37)
  assert ex.birthday(ex.birthday(ada)).age == 38
}

pub fn ex04_parse_command_test() {
  assert ex.parse_command("go north") == Go("north")
  assert ex.parse_command("  take lamp ") == Take("lamp")
  assert ex.parse_command("look") == Look
  assert ex.parse_command("quit") == Quit
  assert ex.parse_command("q") == Quit
  assert ex.parse_command("dance") == Unknown("dance")
}

pub fn ex05_classify_bmi_test() {
  assert ex.classify_bmi(17.0) == "underweight"
  assert ex.classify_bmi(18.5) == "normal"
  assert ex.classify_bmi(24.9) == "normal"
  assert ex.classify_bmi(27.0) == "overweight"
  assert ex.classify_bmi(30.0) == "obese"
}

pub fn ex06_next_light_test() {
  assert ex.next_light(Red) == RedAmber
  assert ex.next_light(RedAmber) == Green
  assert ex.next_light(Green) == Amber
  assert ex.next_light(Amber) == Red
}

pub fn ex07_locate_test() {
  assert ex.locate(#(0, 0)) == "origin"
  assert ex.locate(#(3, 0)) == "x-axis"
  assert ex.locate(#(0, -2)) == "y-axis"
  assert ex.locate(#(1, 1)) == "diagonal"
  assert ex.locate(#(-5, -5)) == "diagonal"
  assert ex.locate(#(4, 7)) == "elsewhere"
}

pub fn ex08_can_comment_test() {
  assert !ex.can_comment(Guest)
  assert !ex.can_comment(Member("Bo", verified: False))
  assert ex.can_comment(Member("Bo", verified: True))
  assert ex.can_comment(Admin("Root"))
}

pub fn ex09_rounded_area_test() {
  assert ex.rounded_area(Rectangle(2.5, 4.0)) == 10
  assert ex.rounded_area(Circle(2.0)) == 13
  assert ex.rounded_area(Triangle(3.0, 4.0, 5.0)) == 6
  assert ex.rounded_area(Triangle(1.0, 1.0, 10.0)) == 0
}
