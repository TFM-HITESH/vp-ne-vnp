// The print interior for Pothi: everything inside the covers, with no cover
// pages, padded to an even number of pages.
#import "template/style.typ": *
#import "front/title-page.typ": title-page
#import "front/copyright.typ": copyright-page

#set document(title: book-title, author: book-author)
#set page(width: trim-width, height: trim-height, margin: margins)
#show: interior

// Front matter is numbered in roman numerals from the title page on.
#counter(page).update(1)
#title-page()
#copyright-page()
#[
  #show: front-matter
  #include "front/preface.typ"
]

#include "chapters/main.typ"

// Books are bound in sheets of two pages. The build script compiles once,
// and if the page count is odd compiles again with --input pad=1.
#if sys.inputs.at("pad", default: "0") == "1" {
  page(header: none, footer: none)[]
}
