import gleam/string

import birdie
import gleeunit

import pocket_watch

pub fn main() {
  gleeunit.main()
}

pub fn label_default_test() {
  let row = fn(label, elapsed) {
    pocket_watch.label_default(label, elapsed) <> "\n"
  }

  let label = "simple"
  let blank = string.repeat(" ", string.length(label))

  {
    row(label, "1ms")
    <> row(blank, "1.2ms")
    <> row(blank, "1.23ms")
    <> row(blank, "12.34ms")
    <> row(blank, "123.45ms")
    <> row(blank, "1234.56ms")
  }
  |> birdie.snap(
    title: "`label_default` should keep labels aligned until `elapsed` is more than 8 columns wide",
  )
}

pub fn time_to_string_test() {
  let row = fn(value) {
    pocket_watch.nanoseconds_float_to_string(value) <> "\n"
  }

  {
    row(1.0)
    <> row(1.0e3)
    <> row(1.0e6)
    <> row(1.0e9)
    <> row(1.0e9 *. 60.0)
    <> row(1.0e9 *. 60.0 *. 60.0)
    <> row(1.0e9 *. 60.0 *. 60.0 *. 24.0)
    <> row(1.0e9 *. 60.0 *. 60.0 *. 24.0 *. 7.0)
  }
  |> string.trim_end
  |> birdie.snap(
    title: "`nanoseconds_float_to_string` should properly format units",
  )
}
