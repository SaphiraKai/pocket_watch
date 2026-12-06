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
    title: "`label.default` should keep labels aligned until `elapsed` is more than 8 columns wide",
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

pub fn summary_do_collect_warmup_rates_test() {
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
  |> summary.show_rates
  |> string.replace(", ", ",\n")
  |> birdie.snap(
    title: "`summary.do_collect` with a mock `elapsed` that gets faster with each run, showing runs per unit time",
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

pub fn step_total_test() {
  let steps =
    int.range(from: 1, to: 10, with: [], run: fn(steps, i) {
      let step =
        Step(label: int.to_string(i), elapsed: int.to_float(i) *. 1.0e6)

      [step, ..steps]
    })
    |> list.reverse

  let total =
    step.total(steps, ", ")
    |> step.humanise

  { total.label <> ": " <> total.elapsed }
  |> birdie.snap(
    title: "`step.total` should properly combine step labels and display the correct sum",
  )
}

pub fn step_percent_test() {
  let steps =
    int.range(from: 1, to: 6, with: [], run: fn(steps, i) {
      let step =
        Step(label: int.to_string(i), elapsed: int.to_float(i) *. 1.0e6)

      [step, ..steps]
    })
    |> list.reverse

  let steps_to_string = fn(steps, precision) {
    { "precision: " <> int.to_string(precision) <> "\n" }
    <> step.percent(steps, precision)
    |> list.map(fn(step) { step.label <> ": " <> step.elapsed })
    |> string.join("\n")
  }

  [
    steps_to_string(steps, -1),
    steps_to_string(steps, 0),
    steps_to_string(steps, 1),
    steps_to_string(steps, 2),
  ]
  |> string.join("\n\n")
  |> birdie.snap(
    title: "`step.percent` should properly format each step's percentage, and clamp the precision to 0 or greater",
  )
}

pub fn step_collect_empty_test() {
  let assert step.Return(steps: [], ..) =
    step.collect(step.do_finish(return: Nil, with: fn() { 0.0 }))
    as "`step.collect` should return an empty list of steps when no steps are added"
}

pub fn step_correction_test() {
  let last_timestamp = booklet.new(#(0.0, False))

  let with = fn() {
    booklet.update(last_timestamp, fn(timestamp) {
      case timestamp {
        #(t, False) -> #(t +. 1.0e6, True)
        #(t, True) -> #(t, False)
      }
    }).0
  }

  let step.Return(steps: steps_1ms_instant, ..) =
    step.collect({
      use <- step.do_next(label: "1", with:)
      use <- step.do_next(label: "2", with:)
      use <- step.do_next(label: "3", with:)

      step.do_finish(Nil, with:)
    })
  booklet.erase(last_timestamp)

  let with = fn() {
    booklet.update(last_timestamp, fn(timestamp) {
      case timestamp {
        #(t, False) -> #(t +. 1.0e6, True)
        #(t, True) -> #(t +. 100.0e6, False)
      }
    }).0
  }

  let step.Return(steps: steps_1ms_100ms, ..) =
    step.collect({
      use <- step.do_next(label: "1", with:)
      use <- step.do_next(label: "2", with:)
      use <- step.do_next(label: "3", with:)

      step.do_finish(Nil, with:)
    })
  booklet.erase(last_timestamp)

  let steps_to_string = fn(header, steps) {
    { header <> "\n" }
    <> steps
    |> list.map(step.humanise)
    |> list.map(fn(step) { step.label <> ": " <> step.elapsed })
    |> string.join("\n")
  }

  [
    steps_to_string("1ms step time, instant callback time", steps_1ms_instant),
    steps_to_string("1ms step time, 100ms callback time", steps_1ms_100ms),
  ]
  |> string.join("\n\n")
  |> birdie.snap(
    title: "`step.do_next` and `step.do_finish` should correct for callback time",
  )
}
