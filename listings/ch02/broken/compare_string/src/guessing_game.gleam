import gleam/int
import gleam/io
import gleam/order
import input

pub fn main() -> Nil {
  io.println("Guess the number!")

  let secret = int.random(100) + 1

  let assert Ok(guess) = input.input(prompt: "Please input your guess: ")

  case int.compare(guess, secret) {
    order.Lt -> io.println("Too small!")
    order.Gt -> io.println("Too big!")
    order.Eq -> io.println("You win!")
  }
}
