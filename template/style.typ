// Shared look of the book: colours, fonts and page geometry.

#let ink-blue = rgb("#23317F")
#let cover-navy = rgb("#0B1026")
#let line-orange = rgb("#E0703F")

#let body-font = "Charis"
#let title-font = "IBM Plex Mono"
#let heading-font = "TeX Gyre Heros"

// Trim size and margins. Pothi asks for at least 0.6 in on every side.
#let trim-width = 7in
#let trim-height = 9in
#let margins = (inside: 23mm, outside: 22mm, top: 27mm, bottom: 28mm)

// Pothi hardcover case geometry for this trim (inches).
#let flap = 0.787in
#let board-width = 7.276in
#let board-height = 9.394in
// Offset of the front trim area inside the front board.
#let board-inset-x = (board-width - trim-width) / 2
#let board-inset-y = (board-height - trim-height) / 2

#let book-title = "VP != VNP"
#let book-author = "Hitesh Shivkumar"
#let edition = "First edition, December 2026"
#let copyright-line = [© 2026 Hitesh Shivkumar]
#let trademark-note = [Anthropic and OpenAI are trademarks of their respective owners. This book is an independent work and is not affiliated with, sponsored by or endorsed by either company.]

// Base text settings for every interior page.
#let interior(body) = {
  set text(font: body-font, size: 11pt, lang: "en")
  set par(
    justify: true,
    leading: 0.62em,
    spacing: 0.62em,
    first-line-indent: 1.2em,
  )

  // Chapter titles: a new right-hand page, a rule, the title set right.
  show heading.where(level: 1): it => {
    pagebreak(weak: true, to: "odd")
    v(6.5cm)
    block(sticky: true, below: 1.2cm, {
      line(length: 100%, stroke: 0.6pt + ink-blue)
      v(0.2cm)
      align(right, text(font: heading-font, size: 24pt, weight: "bold", fill: ink-blue, it.body))
    })
  }

  // Section titles inside a chapter.
  show heading.where(level: 2): it => {
    block(sticky: true, above: 1.5em, below: 0.8em,
      text(font: heading-font, size: 11pt, weight: "bold", fill: ink-blue, it.body))
  }

  body
}

// Front matter pages: roman page numbers at the outer bottom corner.
#let front-matter(body) = {
  set page(numbering: "i", footer: context {
    let n = counter(page).display("i")
    set text(font: heading-font, size: 8pt)
    if calc.odd(here().page()) { align(right, n) } else { align(left, n) }
  })
  body
}

// Marks an exercise as hard.
#let hard = context {
  if target() == "html" {
    html.elem("span", attrs: (class: "hard", title: "Hard exercise"))[♣]
  } else {
    text(fill: line-orange)[♣]
  }
}

// The author's sign-off at the end of the preface, set flush right.
#let signature(body) = context {
  if target() == "html" {
    html.elem("p", attrs: (class: "signature"), body)
  } else {
    v(1em)
    align(right, body)
  }
}
