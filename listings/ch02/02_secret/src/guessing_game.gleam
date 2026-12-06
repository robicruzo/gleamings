import gleam/int
import gleam/io
import input

pub fn main() -> Nil {
  io.println("Guess the number!")

  // ANCHOR: secret
  let secret = int.random(100) + 1
  io.println("The secret number is: " <> int.to_string(secret))
  // ANCHOR_END: secret

  let assert Ok(guess) = input.input(prompt: "Please input your guess: ")

  io.println("You guessed: " <> guess)
}
