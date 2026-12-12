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

#let icon-button(class, label, controls: none) = {
  let attrs = (class: "icon-button " + class, type: "button", "aria-label": label, title: label)
  if controls != none { attrs.insert("aria-controls", controls) }
  html.elem("button", attrs: attrs)
}

#let icon-link(class, label, href) = html.elem("a", attrs: (
  class: "icon-button " + class, href: href, "aria-label": label, title: label,
  target: "_blank", rel: "noopener",
))

#let repository = "https://github.com/TFM-HITESH/vp-ne-vnp"

#let sidebar(current) = html.elem("aside", attrs: (class: "sidebar", id: "sidebar"))[
  #html.elem("div", attrs: (class: "sidebar-title panel-body"))[
    #html.elem("a", attrs: (class: "book-title", href: "index.html"), book-title)
    #html.elem("p", attrs: (class: "book-author"), book-author)
  ]
  #html.elem("hr", attrs: (class: "sidebar-rule panel-body"))
  #html.elem("nav", attrs: (class: "sidebar-nav panel-body", "aria-label": "Contents"))[
    #html.elem("ol")[
      #for (file, label) in contents {
        let attrs = (href: file)
        if file == current { attrs.insert("aria-current", "page") }
        html.elem("li", html.elem("a", attrs: attrs, label))
      }
    ]
  ]
  #html.elem("div", attrs: (class: "sidebar-footer"))[
    #html.elem("a", attrs: (class: "download-button panel-body", href: "vp-ne-vnp.pdf"))[Download PDF]
    #html.elem("div", attrs: (class: "panel-controls"))[
      #icon-button("theme-toggle", "Toggle dark mode")
      #icon-link("source-link", "Source on GitHub", repository)
      #icon-link("report-link", "Report an error", repository + "/issues/new")
      #icon-button("panel-toggle", "Hide contents", controls: "sidebar")
    ]
  ]
]

// Behaviour of the page shell. Saved choices (theme, collapsed panels) are
// applied before the page paints; animations start only after it has.
#let shell-script = ```js
(function () {
  var root = document.documentElement;
  function load(key) { try { return localStorage.getItem(key); } catch (e) { return null; } }
  function save(key, value) { try { localStorage.setItem(key, value); } catch (e) {} }
  var dark = matchMedia("(prefers-color-scheme: dark)");
  var reduced = matchMedia("(prefers-reduced-motion: reduce)");

  root.dataset.theme = load("theme") || (dark.matches ? "dark" : "light");
  if (load("sidebar") === "collapsed") root.dataset.sidebar = "collapsed";
  if (load("toc") === "collapsed") root.dataset.toc = "collapsed";

  dark.addEventListener("change", function (e) {
    if (!load("theme")) root.dataset.theme = e.matches ? "dark" : "light";
  });

  function toggleTheme(button) {
    var next = root.dataset.theme === "dark" ? "light" : "dark";
    function apply() { root.dataset.theme = next; save("theme", next); }
    if (!document.startViewTransition || reduced.matches) { apply(); return; }
    var r = button.getBoundingClientRect();
    var x = r.left + r.width / 2, y = r.top + r.height / 2;
    var radius = Math.hypot(Math.max(x, innerWidth - x), Math.max(y, innerHeight - y));
    root.classList.add("switching-theme");
    var transition = document.startViewTransition(apply);
    transition.finished.finally(function () { root.classList.remove("switching-theme"); });
    transition.ready.then(function () {
      root.animate(
        { clipPath: ["circle(0 at " + x + "px " + y + "px)", "circle(" + radius + "px at " + x + "px " + y + "px)"] },
        { duration: 420, easing: "cubic-bezier(0.22, 1, 0.36, 1)", pseudoElement: "::view-transition-new(root)" }
      );
    });
  }

  function setPanel(button, key, collapsed) {
    if (collapsed) root.dataset[key] = "collapsed"; else delete root.dataset[key];
    button.setAttribute("aria-expanded", String(!collapsed));
    var what = key === "sidebar" ? "contents" : "page outline";
    button.setAttribute("aria-label", (collapsed ? "Show " : "Hide ") + what);
    button.title = button.getAttribute("aria-label");
  }

  // On wide screens the text column scrolls on its own (see the stylesheet);
  // on narrow ones the whole window scrolls.
  function scroller() {
    var main = document.querySelector("main");
    return main && getComputedStyle(main).overflowY === "auto" ? main : document.scrollingElement;
  }
  function onScroll(type, handler) {
    var main = document.querySelector("main");
    addEventListener(type, handler, { passive: true });
    if (main) main.addEventListener(type, handler, { passive: true });
  }

  function highlightSections() {
    var links = Array.prototype.slice.call(document.querySelectorAll(".page-toc a"));
    if (!links.length) return;
    var heads = links.map(function (a) { return document.getElementById(a.hash.slice(1)); });
    var marker = document.querySelector(".page-toc-marker");
    var current = -1, locked = false, unlock = null;
    function show(active) {
      if (active === current) return;
      var previous = current;
      current = active;
      links.forEach(function (a, i) { a.classList.toggle("active", i === active); });
      if (marker) {
        var a = links[active], list = marker.parentNode;
        var top = a.offsetTop, bottom = list.clientHeight - a.offsetTop - a.offsetHeight;
        // The leading end stretches to the new section first, then the
        // trailing end follows with a slight spring, so the line flows.
        var lead = "300ms var(--ease-out)", trail = "520ms cubic-bezier(0.3, 1.35, 0.55, 1) 70ms";
        marker.style.transition = previous < 0 || reduced.matches ? "none"
          : active > previous ? "bottom " + lead + ", top " + trail
          : "top " + lead + ", bottom " + trail;
        marker.style.top = top + "px";
        marker.style.bottom = bottom + "px";
      }
    }
    function update() {
      if (locked) return;
      var active = 0;
      heads.forEach(function (h, i) { if (h && h.getBoundingClientRect().top <= 120) active = i; });
      var s = scroller();
      if (s.scrollTop + s.clientHeight >= s.scrollHeight - 2) active = heads.length - 1;
      show(active);
    }
    // A clicked section stays highlighted while the page scrolls to it, even
    // if a short section at the end means it can't reach the top.
    function release() { locked = false; clearTimeout(unlock); }
    links.forEach(function (a, i) {
      a.addEventListener("click", function () {
        show(i);
        locked = true;
        clearTimeout(unlock);
        unlock = setTimeout(release, 1000);
      });
    });
    onScroll("scrollend", function () { if (locked) { clearTimeout(unlock); unlock = setTimeout(release, 50); } });
    addEventListener("wheel", release, { passive: true });
    addEventListener("touchstart", release, { passive: true });
    addEventListener("keydown", release);
    // Opened at a section's link: that section stays highlighted, even if
    // it sits too near the end to reach the top, until the reader scrolls.
    var linked = links.findIndex(function (a) { return a.hash === location.hash; });
    if (linked >= 0) { show(linked); locked = true; }
    var queued = false;
    onScroll("scroll", function () {
      if (queued) return;
      queued = true;
      requestAnimationFrame(function () { queued = false; update(); });
    });
    update();
  }

  // Browsers restore the window's scroll position on Back and Forward, but
  // not a column's, so the text column's position is kept here.
  function keepScrollPosition() {
    var main = document.querySelector("main");
    if (!main) return;
    var key = "scroll:" + location.pathname;
    var nav = performance.getEntriesByType("navigation")[0];
    if (nav && nav.type === "back_forward" && !location.hash) {
      var saved = null;
      try { saved = sessionStorage.getItem(key); } catch (e) {}
      if (saved) main.scrollTo({ top: +saved, behavior: "instant" });
    }
    addEventListener("pagehide", function () {
      try { sessionStorage.setItem(key, String(main.scrollTop)); } catch (e) {}
    });
    // Let the arrow keys, Page Down and the space bar scroll the text.
    if (scroller() === main && !location.hash) main.focus({ preventScroll: true });
  }

  document.addEventListener("DOMContentLoaded", function () {
    var theme = document.querySelector(".theme-toggle");
    if (theme) theme.addEventListener("click", function () { toggleTheme(theme); });

    [["sidebar", "#sidebar .panel-toggle"], ["toc", "#page-toc .panel-toggle"]].forEach(function (p) {
      var button = document.querySelector(p[1]);
      if (!button) return;
      setPanel(button, p[0], root.dataset[p[0]] === "collapsed");
      button.addEventListener("click", function () {
        var collapsed = root.dataset[p[0]] !== "collapsed";
        setPanel(button, p[0], collapsed);
        save(p[0], collapsed ? "collapsed" : "open");
      });
    });

    keepScrollPosition();
    highlightSections();
    requestAnimationFrame(function () {
      requestAnimationFrame(function () { root.classList.add("animated"); });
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
// typeset here from the headings; the shell script only highlights the
// section currently being read.
#let page-toc(body) = {
  let sections = headings-in(body).filter(h => h.depth >= 2)
  if sections.len() < 2 { return none }
  html.elem("aside", attrs: (class: "page-toc-wrap", id: "page-toc"))[
    #html.elem("div", attrs: (class: "page-toc-box"))[
    #html.elem("div", attrs: (class: "page-toc-head"))[
      #html.elem("p", attrs: (class: "page-toc-title panel-body"))[On this page]
      #icon-button("panel-toggle", "Hide page outline", controls: "page-toc")
    ]
    #html.elem("nav", attrs: (class: "page-toc panel-body", "aria-label": "On this page"))[
      #html.elem("div", attrs: (class: "page-toc-list"))[
      #html.elem("span", attrs: (class: "page-toc-marker", "aria-hidden": "true"))
      #html.elem("ol")[
        #for h in sections {
          let attrs = if h.depth > 2 { (class: "sub") } else { (:) }
          html.elem("li", attrs: attrs, html.elem("a", attrs: (href: "#" + slug(h.body)), h.body))
        }
      ]
      ]
    ]
    ]
  ]
}

#let site-page(path, title, current: none, body) = document(path, title: title)[
  // Every heading gets an id, so each section has its own link.
  #show heading: it => {
    let id = slug(it.body)
    html.elem("h" + str(it.level + 1), attrs: (id: id))[
      #it.body#html.elem("a", attrs: (class: "anchor", href: "#" + id, "aria-label": "Link to this section"))[\#]
    ]
  }
  #html.script(shell-script)
  #html.elem("link", attrs: (rel: "stylesheet", href: versioned("style.css")))
  #sidebar(current)
  #html.elem("main", attrs: (tabindex: "-1"), body)
  #page-toc(body)
]
