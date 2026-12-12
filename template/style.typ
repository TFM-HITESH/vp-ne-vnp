// Shared look of the book: colours, fonts and page geometry.

#let ink-blue = rgb("#23317F")
#let cover-navy = rgb("#0B1026")
#let line-orange = rgb("#E0703F")

#let body-font = "Charis"
#let title-font = "IBM Plex Mono"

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

// Base text settings for every interior page.
#let interior(body) = {
  set text(font: body-font, size: 11pt, lang: "en")
  set par(justify: true, leading: 0.62em)
  body
}
