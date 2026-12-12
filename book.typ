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
#title-page()
#copyright-page()

#include "chapters/main.typ"
