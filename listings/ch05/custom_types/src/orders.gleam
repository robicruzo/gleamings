// ANCHOR: order
pub type Item {
  Item(name: String, price_cents: Int)
}

pub type Order {
  Pending(items: List(Item))
  Paid(items: List(Item), payment_id: String)
  Shipped(items: List(Item), payment_id: String, tracking: String)
  Cancelled(reason: String)
}

// ANCHOR_END: order

// ANCHOR: transitions
pub fn pay(order: Order, payment_id: String) -> Result(Order, String) {
  case order {
    Pending(items:) -> Ok(Paid(items:, payment_id:))
    _ -> Error("Only pending orders can be paid")
  }
}

pub fn ship(order: Order, tracking: String) -> Result(Order, String) {
  case order {
    Paid(items:, payment_id:) -> Ok(Shipped(items:, payment_id:, tracking:))
    _ -> Error("Only paid orders can be shipped")
  }
}

pub fn cancel(order: Order, reason: String) -> Result(Order, String) {
  case order {
    Pending(..) | Paid(..) -> Ok(Cancelled(reason:))
    Shipped(..) -> Error("Too late: the order has shipped")
    Cancelled(..) -> Error("Already cancelled")
  }
}

// ANCHOR_END: transitions

// ANCHOR: remote
pub type RemoteData(data, error) {
  NotAsked
  Loading
  Loaded(data)
  Failed(error)
}

pub fn status_line(users: RemoteData(List(String), String)) -> String {
  case users {
    NotAsked -> "Press the button to load users"
    Loading -> "Loading…"
    Loaded([]) -> "No users yet"
    Loaded(names) -> "Users: " <> join(names)
    Failed(message) -> "Something went wrong: " <> message
  }
}

// ANCHOR_END: remote

fn join(names: List(String)) -> String {
  case names {
    [] -> ""
    [only] -> only
    [first, ..rest] -> first <> ", " <> join(rest)
  }
}
