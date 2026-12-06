pub opaque type Email {
  Email(address: String)
}

pub fn to_string(email: Email) -> String {
  email.address
}
