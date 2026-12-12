// The title page: a light version of the cover artwork, kept inside the
// interior safe margin because Pothi does not print interior pages to bleed.
#import "../template/style.typ": *

#let title-page(art: "../art/build/title.pdf") = page(
  margin: 0.6in, header: none, footer: none,
  {
    place(top + left, image(art, width: 100%, height: 100%))
    place(top + center, dy: 3.95cm - 0.6in - 0.5em,
      text(font: title-font, weight: "bold", size: 48pt, fill: ink-blue, book-title))
    place(top + center, dy: 6.8cm - 0.6in - 0.5em,
      text(font: title-font, size: 15pt, fill: ink-blue.lighten(20%), book-author))
  },
)
