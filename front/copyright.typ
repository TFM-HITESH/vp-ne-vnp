// The copyright page, on the back of the title page.
#import "../template/style.typ": *

#let copyright-page() = page(header: none, footer: none, margin: (x: 0.9in, top: 26mm, bottom: 26mm), {
  set text(size: 9.5pt)
  set align(center + bottom)
  emph(book-title)
  linebreak()
  edition
  v(1.4em)
  copyright-line
  v(1.4em)
  block(width: 78%, trademark-note)
})
