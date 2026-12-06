import ch00_small_stuff as ex

pub fn ex01_seconds_in_hours_test() {
  assert ex.seconds_in_hours(1) == 3600
  assert ex.seconds_in_hours(2) == 7200
  assert ex.seconds_in_hours(0) == 0
}

pub fn ex02_average_test() {
  assert ex.average(1.0, 2.0) == 1.5
  assert ex.average(-4.0, 4.0) == 0.0
}

pub fn ex03_celsius_to_fahrenheit_test() {
  assert ex.celsius_to_fahrenheit(100.0) == 212.0
  assert ex.celsius_to_fahrenheit(0.0) == 32.0
  assert ex.celsius_to_fahrenheit(-40.0) == -40.0
}

pub fn ex04_mean_test() {
  assert ex.mean([1, 2, 3, 4]) == 2
  assert ex.mean([10]) == 10
  assert ex.mean([]) == 0
}

pub fn ex05_greet_test() {
  assert ex.greet("Lucy") == "Hello, Lucy!"
  assert ex.greet("BEAM") == "Hello, BEAM!"
}

pub fn ex06_shout_test() {
  assert ex.shout("  hello there  ") == "HELLO THERE!"
  assert ex.shout("gleam") == "GLEAM!"
}

pub fn ex07_swap_test() {
  assert ex.swap(#(1, "one")) == #("one", 1)
  assert ex.swap(#(True, 2.5)) == #(2.5, True)
}

pub fn ex08_describe_count_test() {
  assert ex.describe_count(0) == "none"
  assert ex.describe_count(1) == "one"
  assert ex.describe_count(2) == "a couple"
  assert ex.describe_count(57) == "many"
}

pub fn ex09_sum_of_squares_test() {
  assert ex.sum_of_squares([1, 2, 3]) == 14
  assert ex.sum_of_squares([]) == 0
}

pub fn ex10_push_front_test() {
  assert ex.push_front([2, 3], 1) == [1, 2, 3]
  assert ex.push_front([], 1) == [1]
}
