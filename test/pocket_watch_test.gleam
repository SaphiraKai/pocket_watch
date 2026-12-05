import gleam/int
import gleam/list
import gleam/string
import gleam/time/duration

import birdie
import booklet
import gleeunit

import pocket_watch
import pocket_watch/label
import pocket_watch/step.{Step}
import pocket_watch/summary.{Summary}

pub fn main() {
  gleeunit.main()
}

pub fn label_default_test() {
  let row = fn(label_string, elapsed) {
    label.default(label_string, elapsed) <> "\n"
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

pub fn summary_do_collect_zero_test() {
  let zero = duration.nanoseconds(0)

  assert summary.do_collect(
      runs: 0,
      warmup: 0,
      with: fn(_) { #(Nil, 0.0) },
      time: fn() { Nil },
    )
    == Summary(
      values: [],
      times: [],
      runs: 0,
      warmup_runs: 0,
      warmup: zero,
      total: zero,
      min: zero,
      max: zero,
      median: zero,
      mean: zero,
    )
    as "`summary.do_collect` with 0 runs and 0 warmup runs did not return an all-zeroes Summary"
}

pub fn summary_do_collect_warmup_test() {
  let runs = 100
  let warmup = 10

  let run_number = booklet.new(0)
  let elapsed = fn(_) {
    let nanoseconds = {
      let runs_so_far = run_number |> booklet.update(int.add(_, 1))

      int.to_float({ runs + warmup } / runs_so_far) *. 1.0e6
    }

    #(Nil, nanoseconds)
  }

  summary.do_collect(runs:, warmup:, with: elapsed, time: fn() { Nil })
  |> summary.show_all
  |> string.replace(", ", ",\n")
  |> birdie.snap(
    title: "`summary.do_collect` with a mock `elapsed` that gets faster with each run",
  )
}

pub fn summary_label_simple_test() {
  let zero = duration.nanoseconds(0)
  let summary =
    Summary(
      values: [],
      times: [],
      runs: 0,
      warmup_runs: 0,
      warmup: zero,
      total: zero,
      min: zero,
      max: zero,
      median: zero,
      mean: zero,
    )

  {
    { summary.label_simple("test", summary) <> "\n\n" }
    <> summary.label_simple("another test", summary)
  }
  |> birdie.snap(
    title: "`summary.label_simple` should align the summary information with the end of the header",
  )
}
