import gleam/io
import input

pub fn main() -> Nil {
  io.println("Guess the number!")

  let assert Ok(guess) = input.input(prompt: "Please input your guess: ")

  io.println("You guessed: " <> guess)
}
