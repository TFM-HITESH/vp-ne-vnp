// Shared look of the book: colours, fonts and page geometry.

#let ink-blue = rgb("#23317F")
#let cover-navy = rgb("#0B1026")
#let line-orange = rgb("#E0703F")

#let body-font = "Charis"
#let title-font = "IBM Plex Mono"
#let heading-font = "TeX Gyre Heros"

// Trim size and page grid. The page has a text column and, on the outer
// side, a wide margin for notes, captions and small figures. Pothi asks for
// at least 0.6 in on every side.
#let trim-width = 7in
#let trim-height = 9in
#let text-width = 100mm
#let margin-gap = 6mm
#let side-width = 38mm
#let full-width = text-width + margin-gap + side-width
#let inner-margin = 17mm
#let margins = (
  inside: inner-margin,
  outside: trim-width - inner-margin - text-width,
  top: 26mm,
  bottom: 26mm,
)
#let muted = rgb("#6b7080")
#let note-ink = rgb("#3c4150")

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

// Sets content across the full width (text column and margin), keeping it
// to the outer side of the page.
#let across(body) = context {
  if calc.odd(here().page()) { block(width: full-width, body) }
  else { move(dx: -(margin-gap + side-width), block(width: full-width, body)) }
}

// The chapter (or front-matter part) a page belongs to.
#let current-chapter() = {
  let before = query(heading.where(level: 1).before(here()))
  if before.len() == 0 { none } else { before.last() }
}

// Page setup for every interior page: running heads and page numbers.
#let book-pages(body) = {
  set page(
    width: trim-width, height: trim-height, margin: margins,
    header: context {
      // No running head on a page that opens a chapter.
      let opens = query(heading.where(level: 1)).any(h => h.location().page() == here().page())
      let ch = current-chapter()
      if opens or ch == none { return }
      set text(font: heading-font, size: 7.5pt, fill: muted, tracking: 0.08em)
      let title = upper(ch.body)
      let label = if ch.numbering != none {
        [CHAPTER #counter(heading).at(ch.location()).first() #h(0.6em) #title]
      } else { title }
      across(if calc.odd(here().page()) { align(right, title) } else { label })
    },
    footer: context {
      let n = counter(page).display(page.numbering)
      set text(font: heading-font, size: 8pt, fill: muted)
      across(if calc.odd(here().page()) { align(right, n) } else { n })
    },
  )
  body
}

// Base text settings for every interior page.
#let interior(body) = {
  set text(font: body-font, size: 11pt, lang: "en")
  set par(
    justify: true,
    leading: 0.66em,
    spacing: 0.66em,
    first-line-indent: 1.2em,
  )
  show link: set text(fill: ink-blue)

  // Chapter titles: a new right-hand page, the chapter number, then the
  // title over a rule, across the text column and the margin.
  show heading.where(level: 1): it => {
    pagebreak(weak: true, to: "odd")
    v(2.2cm)
    across({
      set par(first-line-indent: 0pt, justify: false)
      if it.numbering != none {
        text(font: heading-font, size: 10pt, weight: "bold", fill: line-orange.darken(10%), tracking: 0.1em,
          [CHAPTER #counter(heading).display("1")])
        v(0.2cm)
      }
      text(font: heading-font, size: 28pt, weight: "bold", fill: ink-blue, it.body)
      v(0.1cm)
      line(length: 100%, stroke: 0.6pt + ink-blue)
    })
    v(1cm)
  }

  // Section titles inside a chapter.
  show heading.where(level: 2): it => {
    block(sticky: true, above: 1.5em, below: 0.8em,
      text(font: heading-font, size: 11pt, weight: "bold", fill: ink-blue, it.body))
  }

  body
}

// Front matter pages: roman page numbers.
#let front-matter(body) = {
  set page(numbering: "i")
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

// ---------------------------------------------------------------- the margin
//
// Notes, captions and small figures sit in the outer margin. In the PDF they
// are placed beside the text; on the website they become asides that the
// stylesheet floats into a side column, or shows inline on narrow screens.

#let note-style(body) = {
  set text(size: 8pt, fill: note-ink)
  set par(justify: false, first-line-indent: 0pt, leading: 0.5em, spacing: 0.6em)
  set align(left)
  body
}

// Horizontal offset of the margin from the left edge of the text column.
#let margin-dx(page) = if calc.odd(page) { text-width + margin-gap } else { -(margin-gap + side-width) }

// A figure or table number within the current chapter, such as 1.4.
#let numbered(kind) = context {
  let ch = counter(heading).get().first()
  let n = counter(kind).get().first()
  [#ch.#n]
}

#let caption-label(name, kind) = text(font: heading-font, weight: "bold", size: 7.5pt, fill: ink-blue,
  [#name #numbered(kind)])

// Content in the margin, level with the paragraph that follows it.
#let side(body, dy: 0pt) = context {
  if target() == "html" {
    html.elem("aside", attrs: (class: "margin-note"), body)
  } else {
    place(left, dx: margin-dx(here().page()), dy: dy, box(width: side-width, note-style(body)))
  }
}

// A numbered note anchored to a point in a sentence. The mark goes in the
// text and the note in the margin, level with the line that holds the mark.
#let sidenote-count = counter("sidenote")
#let sidenote(body) = {
  sidenote-count.step()
  context {
    let n = str(sidenote-count.get().first())
    let mark = text(fill: ink-blue, weight: "bold", super(n))
    if target() == "html" {
      html.elem("sup", attrs: (class: "note-mark"), n)
      html.elem("span", attrs: (class: "margin-note sidenote"), [#html.elem("sup", n) #body])
    } else {
      mark
      let pos = here().position()
      let column-left = if calc.odd(pos.page) { inner-margin } else { margins.outside }
      box(width: 0pt, place(top + left, dx: column-left + margin-dx(pos.page) - pos.x, dy: -0.75em,
        box(width: side-width, note-style([#mark#h(0.15em)#body]))))
    }
  }
}

// A figure in the text column with its numbered caption in the margin.
#let side-figure(body, caption, kind: image, dy: 0pt) = {
  let key = figure.where(kind: kind)
  let name = if kind == table { "Table" } else { "Figure" }
  counter(key).step()
  context {
    if target() == "html" {
      html.elem("figure", attrs: (class: "side-figure"), {
        body
        html.elem("figcaption", [#caption-label(name, key) #caption])
      })
    } else {
      block(above: 1.5em, below: 1.5em, breakable: false, {
        side([#caption-label(name, key)#h(0.3em)#caption], dy: dy)
        body
      })
    }
  }
}

// A small numbered figure in the margin, anchored to a point in a sentence.
// With end-here, its bottom lines up with the anchor line instead of its top.
#let margin-figure(drawing, caption, end-here: false) = {
  let key = figure.where(kind: image)
  counter(key).step()
  context {
    let content = note-style({
      drawing
      v(2mm)
      [#caption-label("Figure", key)#h(0.3em)#caption]
    })
    if target() == "html" {
      html.elem("span", attrs: (class: "margin-note margin-figure"), content)
    } else {
      let pos = here().position()
      let column-left = if calc.odd(pos.page) { inner-margin } else { margins.outside }
      let box-content = box(width: side-width, content)
      let dy = if end-here { -measure(box-content).height - 0.6em } else { -0.75em }
      box(width: 0pt, place(top + left, dx: column-left + margin-dx(pos.page) - pos.x, dy: dy, box-content))
    }
  }
}
