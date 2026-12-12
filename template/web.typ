// Page shell for the online edition: the contents sidebar and the reading
// column. Chapters add themselves to `contents` as they are published.
#import "style.typ": book-title, book-author

// Entries shown in the sidebar, in order: (file, label).
#let contents = (
  ("index.html", "Cover"),
)

#let sidebar(current) = html.elem("aside", attrs: (class: "sidebar"))[
  #html.elem("a", attrs: (class: "book-title", href: "index.html"), book-title)
  #html.elem("p", attrs: (class: "book-author"), book-author)
  #html.elem("nav", attrs: ("aria-label": "Contents"))[
    #html.elem("ol")[
      #for (file, label) in contents {
        let attrs = (href: file)
        if file == current { attrs.insert("aria-current", "page") }
        html.elem("li", html.elem("a", attrs: attrs, label))
      }
    ]
  ]
]

#let site-page(path, title, current: none, body) = document(path, title: title)[
  #html.elem("link", attrs: (rel: "stylesheet", href: "style.css"))
  #sidebar(current)
  #html.elem("main", body)
]
