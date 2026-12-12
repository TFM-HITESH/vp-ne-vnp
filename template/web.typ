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

  // Section tracking. "On this page" and the reading-progress bar are both
  // typeset from the headings; this only measures the page and updates them:
  // which section is being read, and how far through each one the reader is.
  function trackSections() {
    function all(selector) { return Array.prototype.slice.call(document.querySelectorAll(selector)); }
    var outline = all(".page-toc a"), segments = all(".progress-segment");
    var source = outline.length ? outline : segments;
    if (!source.length) return;
    var heads = source.map(function (a) { return document.getElementById(a.hash.slice(1)); });
    var marker = document.querySelector(".page-toc-marker");
    var bar = document.querySelector(".reading-progress");
    var fills = segments.map(function (a) { return a.querySelector(".progress-fill"); });
    var offset = 120, starts = [], maxScroll = 0;
    var current = -1, locked = false, unlock = null;

    // Each section owns the stretch of scrolling from its heading reaching
    // the top of the window to the next heading doing so.
    function measure() {
      maxScroll = Math.max(0, document.documentElement.scrollHeight - innerHeight);
      starts = heads.map(function (h, i) {
        if (i === 0 || !h) return 0;
        // Measured from where a jump to the section leaves its heading, so a
        // section chosen from either list starts empty.
        var margin = parseFloat(getComputedStyle(h).scrollMarginTop) || 0;
        return Math.min(maxScroll, Math.max(0, h.getBoundingClientRect().top + scrollY - margin - 1));
      });
      if (!bar) return;
      bar.hidden = maxScroll < 40;
      segments.forEach(function (a, i) {
        a.style.flexGrow = Math.max(end(i) - starts[i], maxScroll * 0.04, 1);
      });
    }
    function end(i) { return i + 1 < starts.length ? starts[i + 1] : maxScroll; }

    function fill() {
      fills.forEach(function (f, i) {
        var length = end(i) - starts[i];
        var t = length > 0 ? (scrollY - starts[i]) / length : (scrollY >= end(i) ? 1 : 0);
        f.style.transform = "scaleX(" + Math.min(1, Math.max(0, t)) + ")";
      });
    }

    function show(active) {
      if (active === current) return;
      var previous = current;
      current = active;
      outline.forEach(function (a, i) { a.classList.toggle("active", i === active); });
      segments.forEach(function (a, i) { a.classList.toggle("current", i === active); });
      if (marker && outline.length) {
        var a = outline[active], list = marker.parentNode;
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
      fill();
      if (locked) return;
      var active = 0;
      heads.forEach(function (h, i) { if (h && h.getBoundingClientRect().top <= offset) active = i; });
      if (scrollY >= maxScroll - 2) active = heads.length - 1;
      show(active);
    }

    // A section chosen from either list stays highlighted while the page
    // scrolls to it, even if it sits too near the end to reach the top.
    function release() { locked = false; clearTimeout(unlock); }
    outline.concat(segments).forEach(function (a) {
      a.addEventListener("click", function () {
        show(source.findIndex(function (s) { return s.hash === a.hash; }));
        locked = true;
        clearTimeout(unlock);
        unlock = setTimeout(release, 1000);
      });
    });
    addEventListener("scrollend", function () { if (locked) { clearTimeout(unlock); unlock = setTimeout(release, 50); } });
    addEventListener("wheel", release, { passive: true });
    addEventListener("touchstart", release, { passive: true });
    addEventListener("keydown", release);
    var linked = source.findIndex(function (a) { return a.hash === location.hash; });
    if (linked >= 0) { show(linked); locked = true; }

    var queued = false;
    function schedule() {
      if (queued) return;
      queued = true;
      requestAnimationFrame(function () { queued = false; update(); });
    }
    addEventListener("scroll", schedule, { passive: true });
    addEventListener("resize", function () { measure(); schedule(); });
    if (document.fonts) document.fonts.ready.then(function () { measure(); schedule(); });
    addEventListener("load", function () { measure(); schedule(); });
    measure();
    update();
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

    trackSections();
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

// Each section of a page with the content that follows its heading, up to
// the next heading.
#let sections-in(it) = {
  if type(it) != content { return () }
  if it.has("children") and it.children.any(c => type(c) == content and c.func() == heading) {
    let out = ()
    let current = none
    let rest = ()
    for c in it.children {
      if type(c) == content and c.func() == heading {
        if current != none { out.push((current, rest)) }
        current = c
        rest = ()
      } else if current != none {
        rest.push(c)
      }
    }
    if current != none { out.push((current, rest)) }
    return out
  }
  if it.has("children") {
    for c in it.children {
      let found = sections-in(c)
      if found.len() > 0 { return found }
    }
    return ()
  }
  if it.has("body") { return sections-in(it.body) }
  ()
}

// The opening paragraphs of a section, for its preview.
#let opening(rest, count: 2) = {
  let paragraphs = ()
  let current = ()
  for c in rest + (parbreak(),) {
    if type(c) == content and c.func() == parbreak {
      if current.any(x => type(x) == content and x.func() != [ ].func()) { paragraphs.push(current.join()) }
      current = ()
    } else if type(c) == content and c.func() != heading {
      current.push(c)
    }
  }
  paragraphs.slice(0, calc.min(count, paragraphs.len()))
}

// Reading progress: a bar across the top of the text, in one segment per
// section, each filling as that section is read. Hovering a segment shows a
// preview of the section; clicking it goes there.
#let reading-progress(body) = {
  let sections = sections-in(body).filter(((h, rest)) => h.depth >= 2)
  if sections.len() == 0 { return none }
  html.elem("nav", attrs: (class: "reading-progress", "aria-label": "Sections of this page"), {
    for (n, (h, rest)) in sections.enumerate() {
      html.elem("a", attrs: (class: "progress-segment", href: "#" + slug(h.body)), {
        html.elem("span", attrs: (class: "progress-track"), html.elem("span", attrs: (class: "progress-fill")))
        html.elem("div", attrs: (class: "progress-preview", "aria-hidden": "true"), {
          html.elem("p", attrs: (class: "preview-count"), [Section #(n + 1) of #sections.len()])
          html.elem("p", attrs: (class: "preview-title"), h.body)
          // The whole segment is a link, so links inside the preview are
          // shown as plain text.
          html.elem("div", attrs: (class: "preview-text"), {
            show link: it => it.body
            for p in opening(rest) { html.elem("p", p) }
          })
        })
      })
    }
  })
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
  #html.elem("main", { reading-progress(body); body })
  #page-toc(body)
]
