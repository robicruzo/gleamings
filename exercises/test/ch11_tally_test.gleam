import ch11_tally.{Options} as ex
import gleam/dict
import gleam/option.{None, Some}

pub fn ex01_parse_setting_test() {
  assert ex.parse_setting("name = Ada") == Ok(#("name", "Ada"))
  assert ex.parse_setting("port=8080") == Ok(#("port", "8080"))
  assert ex.parse_setting("url = a=b") == Ok(#("url", "a=b"))
  assert ex.parse_setting("nonsense") == Error(Nil)
  assert ex.parse_setting(" = x") == Error(Nil)
}

pub fn ex02_parse_config_test() {
  assert ex.parse_config("# comment\nname = Ada\n\nport = 80")
    == Ok(dict.from_list([#("name", "Ada"), #("port", "80")]))
  assert ex.parse_config("name = Ada\noops")
    == Error("line 2: expected key = value")
  assert ex.parse_config("  # indented comment\n\n") == Ok(dict.new())
  assert ex.parse_config("a = 1\n\n\n= 2")
    == Error("line 4: expected key = value")
}

pub fn ex03_average_by_category_test() {
  assert ex.average_by_category([#("food", 10), #("fun", 5), #("food", 21)])
    == [#("food", 15), #("fun", 5)]
  assert ex.average_by_category([]) == []
}

pub fn ex04_parse_options_test() {
  assert ex.parse_options(["data.csv"]) == Ok(Options("data.csv", False, None))
  assert ex.parse_options(["--verbose", "data.csv", "--limit", "3"])
    == Ok(Options("data.csv", True, Some(3)))
  assert ex.parse_options(["--limit", "10", "x"])
    == Ok(Options("x", False, Some(10)))
  assert ex.parse_options([]) == Error("missing file")
  assert ex.parse_options(["--verbose"]) == Error("missing file")
  assert ex.parse_options(["a", "b"]) == Error("too many files")
  assert ex.parse_options(["a", "--limit"]) == Error("--limit needs a number")
  assert ex.parse_options(["a", "--limit", "lots"])
    == Error("--limit needs a number")
  assert ex.parse_options(["a", "--colour"]) == Error("unknown flag: --colour")
}

pub fn ex05_format_table_test() {
  assert ex.format_table([["name", "qty"], ["apple", "3"], ["kiwi", "12"]])
    == "name   qty\napple  3\nkiwi   12"
  assert ex.format_table([["a"]]) == "a"
  assert ex.format_table([]) == ""
}
