// The front cover: the right-hand end of the cover artwork with the title.
#import "../template/style.typ": *

// Artwork canvas, kept in step with art/generate.py ("cover" preset).
#let canvas-width = 2 * flap + 2 * board-width + 2in
#let canvas-height = 2 * flap + board-height

// The artwork at full size. The fixed-size box stops Typst from shrinking
// the oversized image to fit the page.
#let cover-art(art) = box(width: canvas-width, height: canvas-height,
  image(art, width: 100%, height: 100%))

// Title and author, positioned from the top-left corner of the front trim.
#let cover-text = {
  // Shifted slightly left: the heavier right half of the title would
  // otherwise pull its visual centre off the middle of the cover.
  place(top + left, dx: trim-width / 2 - 0.3cm, dy: 4.4cm,
    place(center + horizon,
      text(font: title-font, weight: "bold", size: 58pt, fill: white, book-title)))
  place(top + left, dx: trim-width / 2, dy: 7.2cm,
    place(center + horizon,
      text(font: title-font, size: 17pt, fill: white.darken(15%), book-author)))
}

// A full page showing the front cover, for the reading PDF and the website.
#let front-cover(art: "../art/build/cover.pdf") = page(
  width: trim-width, height: trim-height, margin: 0pt, header: none, footer: none,
  {
    // The canvas ends at the outer edge of the right flap; the front trim
    // sits one flap plus the board inset in from that edge.
    let dx = trim-width + flap + board-inset-x - canvas-width
    let dy = -(flap + board-inset-y)
    place(top + left, dx: dx, dy: dy, cover-art(art))
    cover-text
  },
)
