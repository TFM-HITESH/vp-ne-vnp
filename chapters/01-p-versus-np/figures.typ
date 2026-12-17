// Figures and margin material for Chapter 1.
#import "../../template/style.typ": *

#let timeline-events = (
  ("1930", [Gödel announces his incompleteness result at Königsberg.]),
  ("1956", [In March, Gödel writes to von Neumann about the length of proofs.]),
  ("1957", [Von Neumann dies in February without replying.]),
  ("1971", [Stephen Cook states the P versus NP problem.]),
  ("1973", [Leonid Levin arrives at the same question independently.]),
  ("1988", [Gödel's letter comes to light.]),
)

// A timeline for the margin, read downwards.
#let timeline = context {
  let title = [From Gödel to Cook]
  if target() == "html" {
    html.elem("p", attrs: (class: "note-title"), title)
    html.elem("ol", attrs: (class: "timeline"), {
      for (year, what) in timeline-events {
        html.elem("li", { html.elem("span", attrs: (class: "year"), year); [ ]; what })
      }
    })
  } else {
    text(font: heading-font, weight: "bold", size: 7.5pt, fill: ink-blue, title)
    v(1.6mm)
    grid(
      columns: (9mm, 1fr),
      row-gutter: 3.2mm,
      ..timeline-events.map(((year, what)) => (
        text(font: heading-font, size: 7.5pt, weight: "bold", fill: line-orange.darken(10%), year),
        box(inset: (left: 2.4mm), stroke: (left: 0.6pt + ink-blue.lighten(50%)), what),
      )).flatten(),
    )
  }
}

// The statement ∀x (x + 0 = x) broken into its nine symbols.
#let symbols-figure = {
  let symbols = ($forall$, $x$, $($, $x$, $+$, $0$, $=$, $x$, $)$)
  let cell = text-width / 9
  set par(first-line-indent: 0pt, justify: false)
  align(center, grid(
    columns: (cell,) * symbols.len(),
    rows: (cell, 4.6mm),
    ..symbols.map(s => box(width: cell, height: cell, stroke: 0.6pt + ink-blue, fill: ink-blue.lighten(93%),
      align(center + horizon, text(size: 15pt, fill: ink-blue, s)))),
    ..range(1, symbols.len() + 1).map(i => align(center + bottom, text(font: heading-font, size: 7pt, fill: muted, str(i)))),
  ))
}
