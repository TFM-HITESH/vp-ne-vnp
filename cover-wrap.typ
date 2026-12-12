// The hardcover case wrap for Pothi: back, spine and front on one sheet.
//
// Pothi's formula, in inches:
//   width  = flap + board + spine + board + flap
//   spine  = 0.157 + 0.001968 x interior pages
//   height = flap + board height + flap
//
// Compile with --input pages=<interior page count>.
#import "template/style.typ": *
#import "front/cover.typ": canvas-width, cover-art, cover-text

#let pages = int(sys.inputs.at("pages", default: "252"))
#let spine = 0.157in + 0.001968in * pages
#let wrap-width = 2 * flap + 2 * board-width + spine
#let wrap-height = 2 * flap + board-height

#set document(title: book-title + " (cover)", author: book-author)
#set page(width: wrap-width, height: wrap-height, margin: 0pt)

// The artwork is anchored at the right-hand flap so the front matches the
// reading edition; the back shows as much of the canvas as the spine leaves.
#place(top + left, dx: wrap-width - canvas-width, cover-art("../art/build/cover.pdf"))

// Front cover text, positioned from the top-left corner of the front trim.
#place(top + left,
  dx: wrap-width - flap - board-inset-x - trim-width,
  dy: flap + board-inset-y,
  cover-text)

// Spine, reading top to bottom. Thin books get a plain spine.
#let spine-label(dy, content) = place(top + left,
  dx: flap + board-width + spine / 2, dy: flap + dy,
  place(center + horizon, rotate(90deg, reflow: true, content)))
#if spine >= 0.4in {
  spine-label(4.2cm, text(font: title-font, weight: "bold", size: 16pt, fill: white, book-title))
  spine-label(8.7cm, text(font: title-font, size: 11pt, fill: white.darken(15%), book-author))
}
