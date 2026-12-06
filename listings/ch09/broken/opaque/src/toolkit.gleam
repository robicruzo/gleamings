import toolkit/email

pub fn main() -> String {
  let fake = email.Email("definitely not an email")
  email.to_string(fake)
}
