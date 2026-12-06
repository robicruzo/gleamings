import gleam/int
import gleam/io
import gleam/order
import gleam/string
import input

pub fn main() -> Nil {
  io.println("Guess the number!")

  let secret = int.random(100) + 1

  let assert Ok(guess) = input.input(prompt: "Please input your guess: ")

  // ANCHOR: parse
  case int.parse(string.trim(guess)) {
    Error(Nil) -> io.println("That's not a number!")
    Ok(number) ->
      case int.compare(number, secret) {
        order.Lt -> io.println("Too small!")
        order.Gt -> io.println("Too big!")
        order.Eq -> io.println("You win!")
      }
  }
  // ANCHOR_END: parse
}
