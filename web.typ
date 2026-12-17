// The online edition, built with Typst's bundle export: one HTML page per
// part of the book plus the stylesheet, fonts and cover image they use.
#import "template/style.typ": *
#import "template/web.typ": site-page, versioned
#import "front/cover.typ": front-cover

#asset("style.css", read("web/style.css"))
#for file in (
  "charis/Charis-Regular.ttf",
  "charis/Charis-Italic.ttf",
  "charis/Charis-Bold.ttf",
  "charis/Charis-BoldItalic.ttf",
  "ibm-plex-mono/IBMPlexMono-Regular.otf",
  "ibm-plex-mono/IBMPlexMono-Bold.otf",
  "tex-gyre-heros/texgyreheros-regular.otf",
  "tex-gyre-heros/texgyreheros-bold.otf",
) {
  asset("fonts/" + file.split("/").last(), read("fonts/" + file, encoding: none))
}

// The front cover, rendered from the same source as the printed book.
#document("img/cover.png", title: [Cover])[
  #set page(width: trim-width, height: trim-height)
  #front-cover(art: "../art/build/cover.pdf")
]

#site-page("index.html", book-title, current: "index.html")[
  #html.elem("div", attrs: (class: "home"))[
    #html.elem("img", attrs: (class: "cover", src: versioned("img/cover.png"), alt: "Cover of " + book-title))
    #html.elem("div")[
      #html.elem("h1", book-title)
      #html.elem("p", attrs: (class: "author"), book-author)
      #html.elem("p", attrs: (class: "actions"))[
        #html.elem("a", attrs: (class: "download-button", href: "vp-ne-vnp.pdf"))[Download PDF]
      ]
      #html.elem("div", attrs: (class: "colophon"))[
        #html.elem("p", edition)
        #html.elem("p", copyright-line)
        #html.elem("p", attrs: (class: "trademark"), trademark-note)
      ]
    ]
  ]
]

#site-page("preface.html", "Preface", current: "preface.html")[
  #html.elem("article", attrs: (class: "column"))[
    #include "front/preface.typ"
  ]
]

#site-page("chapter-1.html", "P versus NP", current: "chapter-1.html")[
  #html.elem("article", attrs: (class: "column"))[
    #set heading(numbering: (..n) => if n.pos().len() <= 2 { numbering("1.1", ..n.pos()) })
    #include "chapters/01-p-versus-np/chapter.typ"
  ]
]
