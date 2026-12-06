import ch03_values as ex

pub fn ex01_normalise_name_test() {
  assert ex.normalise_name("  aDA lOVELACE ") == "Ada lovelace"
  assert ex.normalise_name("grace") == "Grace"
}

pub fn ex02_split_name_test() {
  assert ex.split_name("Ada King Lovelace") == #("Ada", "King Lovelace")
  assert ex.split_name("Grace Hopper") == #("Grace", "Hopper")
  assert ex.split_name("Cher") == #("Cher", "")
}

pub fn ex03_rotate_test() {
  assert ex.rotate(#(1, 2, 3)) == #(2, 3, 1)
  assert ex.rotate(#("a", "b", "c")) == #("b", "c", "a")
}

pub fn ex04_add_to_cart_test() {
  let original = ["milk", "bread"]
  let updated = ex.add_to_cart(original, "eggs")
  assert updated == ["eggs", "milk", "bread"]
  assert original == ["milk", "bread"]
}

pub fn ex05_clock_test() {
  assert ex.clock(3725) == "1:02:05"
  assert ex.clock(59) == "0:00:59"
  assert ex.clock(0) == "0:00:00"
  assert ex.clock(36_000) == "10:00:00"
}

pub fn ex06_bump_test() {
  assert ex.bump(#(1, 4, 2), "major") == #(2, 0, 0)
  assert ex.bump(#(1, 4, 2), "minor") == #(1, 5, 0)
  assert ex.bump(#(1, 4, 2), "patch") == #(1, 4, 3)
  assert ex.bump(#(1, 4, 2), "banana") == #(1, 4, 2)
}
