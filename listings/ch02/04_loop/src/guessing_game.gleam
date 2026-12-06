import gleam/int
import gleam/io
import gleam/order
import gleam/string
import input

pub fn main() -> Nil {
  io.println("Guess the number!")
  let secret = int.random(100) + 1
  play(secret)
}

// ANCHOR: play
fn play(secret: Int) -> Nil {
  case input.input(prompt: "Please input your guess: ") {
    Error(Nil) -> io.println("\nNo more input. Bye!")
    Ok(guess) ->
      case int.parse(string.trim(guess)) {
        Error(Nil) -> {
          io.println("Please type a whole number.")
          play(secret)
        }
        Ok(number) ->
          case int.compare(number, secret) {
            order.Lt -> {
              io.println("Too small!")
              play(secret)
            }
            order.Gt -> {
              io.println("Too big!")
              play(secret)
            }
            order.Eq -> io.println("You win!")
          }
      }
  }
}
// ANCHOR_END: play
