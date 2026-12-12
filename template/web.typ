// Page shell for the online edition: the contents sidebar and the reading
// column. Chapters add themselves to `contents` as they are published.
#import "style.typ": book-title, book-author

// Build version, appended to asset URLs so browsers fetch fresh copies after
// every deploy instead of reusing cached ones. Set by scripts/build-web.sh.
#let version = sys.inputs.at("version", default: "dev")
#let versioned(url) = url + "?v=" + version

// Plain text of a piece of content, for building heading ids.
#let plain(it) = {
  if type(it) == str { it }
  else if it.has("text") { it.text }
  else if it.has("children") { it.children.map(plain).join() }
  else if it.has("body") { plain(it.body) }
  else if it.func() == [ ].func() { " " }
  else { "" }
}

// URL fragment for a heading, e.g. "About This Book" -> "about-this-book".
#let slug(body) = lower(plain(body)).replace(regex("[^a-z0-9]+"), "-").trim("-")

// Chapters shown in the sidebar, in reading order: (file, label). The home
// page is reached through the book title at the top of the sidebar.
#let contents = (
  ("preface.html", "Preface"),
)

#let sidebar(current) = html.elem("aside", attrs: (class: "sidebar"))[
  #html.elem("div", attrs: (class: "sidebar-header"))[
    #html.elem("a", attrs: (class: "book-title", href: "index.html"), book-title)
    #html.elem("button", attrs: (class: "theme-toggle", type: "button", "aria-label": "Toggle dark mode", title: "Toggle dark mode"))
  ]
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

// Light / dark switch. A saved choice is applied before the page paints;
// with no saved choice the page follows the system setting.
#let theme-script = ```js
(function () {
  var root = document.documentElement;
  var saved = null;
  try { saved = localStorage.getItem("theme"); } catch (e) {}
  if (saved) root.dataset.theme = saved;
  function isDark() {
    return root.dataset.theme ? root.dataset.theme === "dark"
      : matchMedia("(prefers-color-scheme: dark)").matches;
  }
  var sun = '<svg viewBox="0 0 24 24" width="18" height="18" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" aria-hidden="true"><circle cx="12" cy="12" r="4"/><path d="M12 2v2M12 20v2M4.9 4.9l1.4 1.4M17.7 17.7l1.4 1.4M2 12h2M20 12h2M4.9 19.1l1.4-1.4M17.7 6.3l1.4-1.4"/></svg>';
  var moon = '<svg viewBox="0 0 24 24" width="18" height="18" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" stroke-linejoin="round" aria-hidden="true"><path d="M21 12.8A9 9 0 1 1 11.2 3a7 7 0 0 0 9.8 9.8z"/></svg>';
  function label(button) { button.innerHTML = isDark() ? sun : moon; }
  document.addEventListener("DOMContentLoaded", function () {
    var button = document.querySelector(".theme-toggle");
    if (!button) return;
    label(button);
    button.addEventListener("click", function () {
      root.dataset.theme = isDark() ? "light" : "dark";
      try { localStorage.setItem("theme", root.dataset.theme); } catch (e) {}
      label(button);
    });
  });
})();
```.text

// Every heading inside a piece of content, in order.
#let headings-in(it) = {
  if type(it) != content { () }
  else if it.func() == heading { (it,) }
  else if it.has("children") { it.children.map(headings-in).flatten() }
  else if it.has("body") { headings-in(it.body) }
  else { () }
}

// "On this page": the page's sections, listed beside the text. The list is
// typeset here from the headings; the script only highlights the section
// currently being read.
#let page-toc(body) = {
  let sections = headings-in(body).filter(h => h.depth >= 2)
  if sections.len() < 2 { return none }
  html.elem("aside", attrs: (class: "page-toc-wrap"))[
    #html.elem("nav", attrs: (class: "page-toc", "aria-label": "On this page"))[
      #html.elem("p", attrs: (class: "page-toc-title"))[On this page]
      #html.elem("ol")[
        #for h in sections {
          let attrs = if h.depth > 2 { (class: "sub") } else { (:) }
          html.elem("li", attrs: attrs, html.elem("a", attrs: (href: "#" + slug(h.body)), h.body))
        }
      ]
    ]
  ]
}

#let page-toc-script = ```js
document.addEventListener("DOMContentLoaded", function () {
  var links = Array.prototype.slice.call(document.querySelectorAll(".page-toc a"));
  if (!links.length) return;
  var heads = links.map(function (a) { return document.getElementById(a.hash.slice(1)); });
  function update() {
    var active = 0;
    heads.forEach(function (h, i) {
      if (h && h.getBoundingClientRect().top <= 120) active = i;
    });
    if (window.innerHeight + window.scrollY >= document.body.scrollHeight - 2) active = heads.length - 1;
    links.forEach(function (a, i) { a.classList.toggle("active", i === active); });
  }
  var queued = false;
  window.addEventListener("scroll", function () {
    if (queued) return;
    queued = true;
    requestAnimationFrame(function () { queued = false; update(); });
  }, { passive: true });
  update();
});
```.text

#let site-page(path, title, current: none, body) = document(path, title: title)[
  // Every heading gets an id, so each section has its own link.
  #show heading: it => {
    let id = slug(it.body)
    html.elem("h" + str(it.level + 1), attrs: (id: id))[
      #it.body#html.elem("a", attrs: (class: "anchor", href: "#" + id, "aria-label": "Link to this section"))[\#]
    ]
  }
  #html.script(theme-script)
  #html.script(page-toc-script)
  #html.elem("link", attrs: (rel: "stylesheet", href: versioned("style.css")))
  #sidebar(current)
  #html.elem("main", body)
  #page-toc(body)
]
