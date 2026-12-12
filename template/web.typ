// Page shell for the online edition: the contents sidebar and the reading
// column. Chapters add themselves to `contents` as they are published.
#import "style.typ": book-title, book-author

// Build version, appended to asset URLs so browsers fetch fresh copies after
// every deploy instead of reusing cached ones. Set by scripts/build-web.sh.
#let version = sys.inputs.at("version", default: "dev")
#let versioned(url) = url + "?v=" + version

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

#let site-page(path, title, current: none, body) = document(path, title: title)[
  #html.script(theme-script)
  #html.elem("link", attrs: (rel: "stylesheet", href: versioned("style.css")))
  #sidebar(current)
  #html.elem("main", body)
]
