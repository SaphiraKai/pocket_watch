import gleam/string

pub fn pad_left(this: String, to width: Int) -> String {
  string.repeat(" ", width - string.length(this)) <> this
}

pub fn default(label: String, elapsed: String) -> String {
  "pocket_watch: " <> pad_left(elapsed, to: 8) <> " [" <> label <> "]"
}
