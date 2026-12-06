pub type User {
  User(name: String, email: String)
}

pub fn greeting(user: User) -> String {
  "Hello, " <> user.username
}
