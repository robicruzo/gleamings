import gleeunit
import orders.{
  Cancelled, Failed, Item, Loaded, Loading, NotAsked, Paid, Pending, Shipped,
}
import patterns.{Monday, Saturday}
import records.{Book}
import shapes.{Circle, Rectangle}

pub fn main() -> Nil {
  gleeunit.main()
}

pub fn records_test() {
  let assert [sicp, lyah] = records.examples()
  assert records.citation(lyah) == "Miran Lipovača (2011). Learn You a Haskell."
  assert records.second_edition(sicp).year == 1996
  assert records.second_edition(sicp).pages == 757
  assert records.second_edition(sicp).title == sicp.title
  assert records.is_doorstop(sicp)
  assert !records.is_doorstop(lyah)
  assert records.summary(sicp) == "a classic"
  assert records.summary(lyah) == "a modern book"
  assert records.summary(Book("Big", "Me", 2020, 900)) == "a big modern book"
  assert records.total_pages([sicp, lyah]) == 1057
}

pub fn shapes_test() {
  assert shapes.area(Rectangle(width: 2.0, height: 3.0)) == 6.0
  assert shapes.rounded_area(Circle(radius: 1.0)) == 3
  assert shapes.describe(Circle(0.0)) == "a dot"
  assert shapes.describe(Circle(1.0)) == "a circle"
  assert shapes.describe(Rectangle(2.0, 2.0)) == "a square"
  assert shapes.describe(Rectangle(2.0, 3.0)) == "a rectangle"
  assert shapes.scale(Circle(1.0), 2.0) == Circle(2.0)
}

pub fn patterns_test() {
  assert patterns.is_weekend(Saturday)
  assert !patterns.is_weekend(Monday)
  assert patterns.classify(0) == "zero"
  assert patterns.classify(-5) == "negative"
  assert patterns.classify(4) == "positive and even"
  assert patterns.classify(7) == "positive and odd"
  assert patterns.fizzbuzz(15) == "FizzBuzz"
  assert patterns.fizzbuzz(9) == "Fizz"
  assert patterns.fizzbuzz(10) == "Buzz"
  assert patterns.fizzbuzz(7) == "7"
  assert patterns.greet("Dr. Who") == "Good day, Doctor Who"
  assert patterns.greet("") == "Hello, stranger"
  assert patterns.greet("Ada") == "Hi, Ada"
  assert patterns.describe_coordinates(#(0, 0)) == "the origin"
  assert patterns.describe_coordinates(#(5, 0))
    == "#(5, 0) is on an axis, 5 away"
  assert patterns.describe_coordinates(#(0, 3))
    == "#(0, 3) is on an axis, 3 away"
  assert patterns.describe_coordinates(#(2, 3)) == "somewhere else: 5"
}

pub fn orders_test() {
  let items = [Item("Book", 2000)]
  let order = Pending(items)
  let assert Ok(paid) = orders.pay(order, "pay_1")
  assert paid == Paid(items, "pay_1")
  let assert Ok(shipped) = orders.ship(paid, "TRACK1")
  assert shipped == Shipped(items, "pay_1", "TRACK1")
  assert orders.ship(order, "X") == Error("Only paid orders can be shipped")
  assert orders.cancel(shipped, "oops")
    == Error("Too late: the order has shipped")
  assert orders.cancel(paid, "changed mind") == Ok(Cancelled("changed mind"))
  assert orders.pay(paid, "again") == Error("Only pending orders can be paid")
}

pub fn remote_test() {
  assert orders.status_line(NotAsked) == "Press the button to load users"
  assert orders.status_line(Loading) == "Loading…"
  assert orders.status_line(Loaded([])) == "No users yet"
  assert orders.status_line(Loaded(["Ada", "Grace"])) == "Users: Ada, Grace"
  assert orders.status_line(Failed("timeout"))
    == "Something went wrong: timeout"
}
