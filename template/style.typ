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

// ---------------------------------------------------------------- the margin
//
// Notes, definitions, captions and small figures sit in the outer margin.
// In the PDF they are placed beside the text; on the website they become
// asides that the stylesheet sets in a side column on wide screens and
// inline on narrow ones.

#let html-out() = target() == "html"

// The margin's left edge, measured from the left edge of the page.
#let margin-x(page) = if calc.odd(page) { inner-margin + text-width + margin-gap } else { margins.outside - margin-gap - side-width }
// The text column's left edge, measured from the left edge of the page.
#let column-x(page) = if calc.odd(page) { inner-margin } else { margins.outside }

#let note-style(body) = {
  set text(size: 8pt, fill: note-ink)
  set par(justify: false, first-line-indent: 0pt, leading: 0.5em, spacing: 0.8em)
  set align(left)
  body
}

// The current chapter's number, for numbering figures, tables and the like.
#let chapter-number() = counter(heading).get().first()

#let caption-label(name, key) = context {
  let label = [#name #chapter-number().#counter(key).get().first()]
  if target() == "html" { html.elem("strong", attrs: (class: "caption-label"), label) }
  else { text(font: heading-font, weight: "bold", size: 7.5pt, fill: ink-blue, label) }
}

// Content in the margin, level with the paragraph that follows it. It also
// leaves a marker, so that definitions placed on the same page keep clear.
#let side(body, dy: 0pt) = context {
  if html-out() {
    html.elem("aside", attrs: (class: "margin-note"), body)
  } else {
    let page = here().page()
    let note = box(width: side-width, { note-style({ set par(spacing: 0.6em); body }) })
    place(left, dx: margin-x(page) - column-x(page), dy: dy, note)
    [#metadata((dy: dy, h: measure(note).height))<margin-fixed>]
  }
}

// Definitions and short notes in the margin. In the text they leave only a
// marker; the page foreground then sets them in the margin, each beside the
// line where its term appears, below the one before it and clear of fixed
// captions. If a page's notes would run off its foot, a single note moves up
// just far enough, and several are stacked from the top of the margin.
#let def-gap = 3mm
#let def-note(title, body) = box(width: side-width,
  block(width: 100%, fill: ink-blue.lighten(93%), radius: 2pt, inset: (x: 2.4mm, y: 2.2mm), {
    set text(size: 9pt, fill: rgb("#1f2433"))
    set par(justify: false, first-line-indent: 0pt, leading: 0.52em)
    text(font: heading-font, weight: "bold", size: 8pt, fill: ink-blue, title)
    v(0.9mm)
    body
  }))
#let short-note(mark, body) = box(width: side-width,
  note-style([#text(fill: ink-blue, weight: "bold", super(mark))#h(0.15em)#body]))

#let margin-layout(page) = {
  let marks = query(<margin-def>).filter(m => m.location().page() == page)
  let notes = marks.map(m => if m.value.kind == "note" { short-note(m.value.title, m.value.body) }
    else { def-note(m.value.title, m.value.body) })
  let fixed = query(<margin-fixed>).filter(m => m.location().page() == page)
    .map(m => (top: m.location().position().y + m.value.dy, bottom: m.location().position().y + m.value.dy + m.value.h))
    .sorted(key: f => f.top)
  let wants = marks.map(m => m.location().position().y - 0.8em.to-absolute())
  let foot = trim-height - margins.bottom
  let place-from(starts) = {
    let out = ()
    let y = 0pt
    for (i, note) in notes.enumerate() {
      let h = measure(note).height
      y = calc.max(starts.at(i), y)
      for f in fixed {
        if y < f.bottom + def-gap and y + h > f.top - def-gap { y = f.bottom + def-gap }
      }
      out.push((note: note, y: y))
      y = y + h + def-gap
    }
    out
  }
  let out = place-from(wants)
  if out.len() > 0 and out.last().y + measure(out.last().note).height > foot {
    out = if out.len() == 1 { place-from((foot - measure(out.first().note).height,)) }
      else { place-from(wants.map(_ => margins.top)) }
  }
  out
}

// Draws a page's definitions and notes; the page foreground.
#let margin-foreground = context {
  let page = here().page()
  for n in margin-layout(page) { place(top + left, dx: margin-x(page), dy: n.y, n.note) }
}

// A definition in the margin, with a label for links to it.
#let margin-def(key, title, body) = context {
  if html-out() {
    [#html.elem("span", attrs: (class: "margin-note definition"), {
      html.elem("strong", attrs: (class: "note-title"), title)
      [ ]
      body
    })#label(key)]
  } else {
    [#metadata((kind: "def", title: title, body: body))<margin-def>#metadata(none)#label(key)]
  }
}

// A short numbered note in the margin. Its mark goes in the text.
#let sidenote-count = counter("sidenote")
#let margin-note(body) = {
  sidenote-count.step()
  context {
    let n = str(sidenote-count.get().first())
    if html-out() {
      html.elem("sup", attrs: (class: "note-mark"), n)
      // A note sits inside a paragraph, so its own paragraphs become line breaks.
      html.elem("span", attrs: (class: "margin-note sidenote"), {
        show parbreak: html.elem("span", attrs: (class: "note-break"))
        [#html.elem("sup", n) #body]
      })
    } else {
      text(fill: ink-blue, weight: "bold", super(n))
      [#metadata((kind: "note", title: n, body: body))<margin-def>]
    }
  }
}

// A figure in the text column with its numbered caption in the margin.
#let side-figure(body, caption, kind: image) = {
  let key = figure.where(kind: kind)
  let name = if kind == table { "Table" } else { "Figure" }
  counter(key).step()
  context {
    let label = caption-label(name, key)
    if html-out() {
      html.elem("figure", attrs: (class: "side-figure"), {
        html.frame(body)
        html.elem("figcaption", [#label #caption])
      })
    } else {
      block(above: 1.5em, below: 1.5em, breakable: false, {
        side([#label#h(0.3em)#caption])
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
    if html-out() {
      html.elem("span", attrs: (class: "margin-note margin-figure"), content)
    } else {
      let pos = here().position()
      let note = box(width: side-width, content)
      let dy = if end-here { -measure(note).height - 0.6em.to-absolute() } else { -0.75em.to-absolute() }
      if pos.y + dy < margins.top { dy = margins.top - pos.y }
      box(width: 0pt, place(top + left, dx: margin-x(pos.page) - pos.x, dy: dy, note))
    }
  }
}

// ---------------------------------------------------------------- spacing
// Fine spacing for the printed page. The website leaves it to the stylesheet.
#let vgap(amount) = context if target() == "html" { parbreak() } else { v(amount) }
#let hgap(amount) = context if target() == "html" { [ ] } else { h(amount) }

// A short bulleted list with its bullets set in a narrow column.
#let bullets(..items) = context {
  if target() == "html" {
    html.elem("ul", attrs: (class: "box-list"), for it in items.pos() { html.elem("li", it) })
  } else {
    grid(columns: (1.4em, auto), column-gutter: 0.8em, row-gutter: 0.75em, align: (right, left),
      ..items.pos().map(it => ([•], it)).flatten())
  }
}

// The numbered steps of a proof: each step, and the reason for it.
#let proof-steps(..steps) = context {
  let rows = steps.pos()
  if target() == "html" {
    html.elem("table", attrs: (class: "proof-steps"), for (i, (statement, reason)) in rows.enumerate() {
      html.elem("tr", {
        html.elem("td", attrs: (class: "step"), str(i + 1) + ".")
        html.elem("td", statement)
        html.elem("td", attrs: (class: "reason"), reason)
      })
    })
  } else {
    grid(columns: (1.4em, auto, 1fr), column-gutter: 0.8em, row-gutter: 0.75em, align: (right, left, left),
      ..rows.enumerate().map(((i, (statement, reason))) =>
        ([#(i + 1).], statement, text(size: 9pt, fill: muted, reason))).flatten())
  }
}

// ---------------------------------------------------------------- boxes

#let titled-block(class, title, title-style, body, fill: none, stroke: none, radius: 3pt, inset: (x: 1.1em, y: 0.95em),
  title-gap: 0.35em, body-style: b => b) = context {
  if html-out() {
    html.elem("div", attrs: (class: "book-box " + class), {
      html.elem("p", attrs: (class: "box-title"), title)
      body
    })
  } else {
    block(breakable: false, width: 100%, inset: inset, above: 1.3em, below: 1.3em, fill: fill, stroke: stroke, radius: radius, {
      title-style(title)
      v(title-gap)
      set par(first-line-indent: 0pt)
      body-style(body)
    })
  }
}

// A background aside, such as Box 1.1.
#let aside-box(title, body) = titled-block("aside-box", title,
  t => text(font: heading-font, size: 9pt, weight: "bold", fill: line-orange.darken(25%), t),
  body, fill: line-orange.lighten(92%),
  body-style: b => { set text(size: 9.5pt); set par(leading: 0.55em, spacing: 0.9em); b })

// A worked example.
#let example-box(title, body) = titled-block("example-box", title,
  t => text(font: heading-font, size: 9.5pt, weight: "bold", fill: ink-blue, t),
  body, fill: rgb("#f4f5f8"), inset: (x: 1.1em, y: 1em), title-gap: 0.55em,
  body-style: b => { set par(spacing: 0.85em); b })

// A problem to keep in mind, such as Gödel's problem.
#let problem-box(title, body) = titled-block("problem-box", title,
  t => text(font: heading-font, size: 9.5pt, weight: "bold", fill: ink-blue, t),
  body, fill: ink-blue.lighten(93%), stroke: (left: 2.4pt + ink-blue), radius: (right: 3pt))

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
    foreground: margin-foreground,
    header: context {
      // No running head on a page that opens a chapter.
      let opens = query(heading.where(level: 1)).any(h => h.location().page() == here().page())
      let ch = current-chapter()
      if opens or ch == none { return }
      set text(font: heading-font, size: 7.5pt, fill: muted, tracking: 0.08em)
      let title = upper(ch.body)
      let label = if ch.numbering != none {
        let bar = box(height: 0.9em, baseline: 0.12em, line(angle: 90deg, length: 0.9em, stroke: 0.6pt + ink-blue))
        [CHAPTER #counter(heading).at(ch.location()).first() #h(0.7em) #bar #h(0.7em) #title]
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

// Chapter opening: a large pale number, and beside it a column of the same
// height with the chapter label at the top and the title on the bottom line.
#let number-words = ("One", "Two", "Three", "Four", "Five", "Six", "Seven", "Eight", "Nine", "Ten",
  "Eleven", "Twelve", "Thirteen", "Fourteen", "Fifteen", "Sixteen", "Seventeen", "Eighteen", "Nineteen", "Twenty")
#let chapter-opening(number, title) = {
  set par(first-line-indent: 0pt, justify: false)
  let title-text = text(font: heading-font, size: 46pt, weight: "bold", fill: ink-blue, tracking: -0.01em,
    top-edge: "cap-height", bottom-edge: "baseline", title)
  if number == none {
    block(title-text)
  } else {
    let big = text(font: heading-font, size: 86pt, weight: "bold", fill: ink-blue.lighten(75%),
      top-edge: "cap-height", bottom-edge: "baseline", str(number))
    let words = if number <= number-words.len() { number-words.at(number - 1) } else { str(number) }
    context {
      let h = measure(big).height
      grid(columns: (auto, 1fr), column-gutter: 5mm,
        big,
        block(height: h, {
          text(font: heading-font, size: 12pt, weight: "bold", fill: line-orange.darken(10%), tracking: 0.12em,
            top-edge: "cap-height", bottom-edge: "baseline", upper("Chapter " + words))
          v(1fr)
          title-text
        }),
      )
    }
  }
  v(0.45cm)
  line(length: 100%, stroke: 2pt + line-orange)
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

  // Chapter titles: a new right-hand page, then the chapter opening across
  // the text column and the margin.
  show heading.where(level: 1): it => {
    pagebreak(weak: true, to: "odd")
    // Figures, tables and notes are numbered afresh in each chapter.
    counter(figure.where(kind: image)).update(0)
    counter(figure.where(kind: table)).update(0)
    sidenote-count.update(0)
    v(1.6cm)
    context across(chapter-opening(if it.numbering != none { counter(heading).get().first() } else { none }, it.body))
    v(1cm)
  }

  // Sections: in a chapter, the number in orange and the title in blue; in
  // the front matter, unnumbered and set like subsections.
  show heading.where(level: 2): it => {
    if it.numbering != none {
      // Spacing in points: inside a heading, an em is larger than in the text.
      block(sticky: true, above: 22pt, below: 11pt, {
        set par(first-line-indent: 0pt)
        text(font: heading-font, size: 15pt, weight: "bold", fill: line-orange.darken(10%), counter(heading).display("1.1"))
        h(6.6pt)
        text(font: heading-font, size: 15pt, weight: "bold", fill: ink-blue, it.body)
      })
    } else {
      block(sticky: true, above: 1.5em, below: 0.8em,
        text(font: heading-font, size: 11pt, weight: "bold", fill: ink-blue, it.body))
    }
  }

  // Subsections: a small bold title, kept with the text that follows.
  show heading.where(level: 3): it => block(sticky: true, above: 1.5em, below: 0.7em,
    text(font: heading-font, size: 11pt, weight: "bold", fill: ink-blue, it.body))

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
