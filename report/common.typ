#let decimal(value) = str(calc.round(float(value), digits: 4)).replace(".", ",")
#let pct(value) = str(calc.round(100 * float(value), digits: 2)).replace(".", ",") + "%"
#let tbl(widths, headers, ..cells) = table(
  columns: widths,
  align: left + horizon,
  inset: (x: 5pt, y: 4pt),
  stroke: (x: none, y: 0.45pt + rgb("#cbd5e1")),
  fill: (x, y) => if y == 0 { rgb("#e9eff7") },
  table.header(..headers.map(h => strong(h))),
  ..cells.pos().flatten().map(cell => [#cell]),
)
#let flow(label) = box(
  width: 100%, inset: 6pt, fill: rgb("#eef3fa"), stroke: 0.45pt + rgb("#bac9dc"),
  radius: 3pt, align(center, label),
)
