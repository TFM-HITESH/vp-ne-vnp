// The reading edition: front cover, front matter and chapters, as one PDF.
#import "template/style.typ": *
#import "front/cover.typ": front-cover
#import "front/title-page.typ": title-page
#import "front/copyright.typ": copyright-page

#set document(title: book-title, author: book-author)
#set page(width: trim-width, height: trim-height, margin: margins)
#show: interior

#front-cover()
#page(header: none, footer: none)[] // inside of the front cover
// Front matter is numbered in roman numerals from the title page on.
#counter(page).update(1)
#title-page()
#copyright-page()
#[
  #show: front-matter
  #include "front/preface.typ"
]

#include "chapters/main.typ"
