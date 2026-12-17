// Page shell for the online edition: the contents sidebar and the reading
// column. The contents come from contents.typ.
#import "style.typ": book-title, book-author
#import "../contents.typ": front, parts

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
// Accented letters are written plainly, so "Gödel's" becomes "godels".
#let slug(body) = {
  let s = lower(plain(body))
  for (from, to) in (("ö", "o"), ("ä", "a"), ("ü", "u"), ("é", "e"), ("è", "e"), ("ß", "ss"), ("’", ""), ("'", "")) {
    s = s.replace(from, to)
  }
  s.replace(regex("[^a-z0-9]+"), "-").trim("-")
}

// Every heading inside a piece of content, in order.
#let headings-in(it) = {
  if type(it) != content { () }
  else if it.func() == heading { (it,) }
  else if it.has("children") { it.children.map(headings-in).flatten() }
  else if it.has("child") { headings-in(it.child) }
  else if it.has("body") { headings-in(it.body) }
  else { () }
}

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

// The sections of the page being read, listed under its entry in the
// contents. The script moves the marker to the section being read.
#let page-sections(body) = {
  let sections = headings-in(body).filter(h => h.depth >= 2)
  if sections.len() < 2 { return none }
  html.elem("div", attrs: (class: "page-toc"), html.elem("div", attrs: (class: "page-toc-list"), {
    html.elem("span", attrs: (class: "page-toc-marker", "aria-hidden": "true"))
    html.elem("ol", {
      for h in sections {
        let attrs = if h.depth > 2 { (class: "sub") } else { (:) }
        html.elem("li", attrs: attrs, html.elem("a", attrs: (href: "#" + slug(h.body)), h.body))
      }
    })
  }))
}

// One entry in the contents. Published pages are links; planned chapters are
// listed without one, in a muted colour.
#let contents-entry(entry, current, body) = {
  let file = entry.at("file", default: none)
  let label = {
    if entry.at("number", default: none) != none {
      html.elem("span", attrs: (class: "entry-number"), entry.number)
    }
    html.elem("span", attrs: (class: "entry-title"), entry.title)
  }
  if file == none {
    html.elem("li", attrs: (class: "planned"), html.elem("span", attrs: (class: "entry", title: "Not yet published"), label))
  } else {
    let attrs = (class: "entry", href: file)
    if file == current { attrs.insert("aria-current", "page") }
    html.elem("li", {
      html.elem("a", attrs: attrs, label)
      if file == current { page-sections(body) }
    })
  }
}

#let sidebar(current, body) = html.elem("aside", attrs: (class: "sidebar", id: "sidebar"))[
  #html.elem("div", attrs: (class: "sidebar-title panel-body"))[
    #html.elem("a", attrs: (class: "book-title", href: "index.html"), book-title)
    #html.elem("p", attrs: (class: "book-author"), book-author)
  ]
  #html.elem("hr", attrs: (class: "sidebar-rule panel-body"))
  #html.elem("nav", attrs: (class: "sidebar-nav panel-body", "aria-label": "Contents"))[
    #html.elem("ol", attrs: (class: "front-matter"), {
      for page in front { contents-entry(page, current, body) }
    })
    #for part in parts {
      html.elem("section", attrs: (class: "contents-part"), {
        html.elem("p", attrs: (class: "part-label"), {
          html.elem("span", attrs: (class: "part-number"), "Part " + part.number)
          html.elem("span", attrs: (class: "part-title"), part.title)
        })
        html.elem("ol", { for chapter in part.chapters { contents-entry(chapter, current, body) } })
      })
    }
  ]
  #html.elem("div", attrs: (class: "sidebar-footer"))[
    #html.elem("div", attrs: (class: "footer-icons panel-body"))[
      #icon-button("theme-toggle", "Toggle dark mode")
      #html.elem("a", attrs: (class: "icon-button pdf-link", href: "vp-ne-vnp.pdf", "aria-label": "Open the PDF", title: "Open the PDF"))
      #icon-link("source-link", "Source on GitHub", repository)
      #icon-link("report-link", "Report an error", repository + "/issues/new")
    ]
    #icon-button("panel-toggle", "Hide contents", controls: "sidebar")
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
    button.setAttribute("aria-label", (collapsed ? "Show " : "Hide ") + "contents");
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
      if (bar) bar.hidden = maxScroll < 40;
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
        // The leading end stretches to the new section first and the
        // trailing end follows a moment later, so the line flows.
        var lead = "300ms var(--ease-out)", trail = "480ms var(--ease-out) 80ms";
        marker.style.transition = previous < 0 || reduced.matches ? "none"
          : active > previous ? "bottom " + lead + ", top " + trail
          : "top " + lead + ", bottom " + trail;
        placeMarker();
      }
    }
    function placeMarker() {
      if (!marker || current < 0) return;
      var a = outline[current], list = marker.parentNode;
      marker.style.top = a.offsetTop + "px";
      marker.style.bottom = (list.scrollHeight - a.offsetTop - a.offsetHeight) + "px";
    }
    // The list unfolds when the page opens; place the marker once it has.
    var sectionList = document.querySelector(".page-toc");
    if (sectionList) sectionList.addEventListener("animationend", function () {
      marker.style.transition = "none";
      placeMarker();
    });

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

    // Keep each preview inside the text column, however near the edge its
    // segment is.
    segments.forEach(function (a) {
      var preview = a.querySelector(".progress-preview");
      if (!preview) return;
      function place() {
        preview.style.marginLeft = "0px";
        var area = document.querySelector("main").getBoundingClientRect();
        var r = preview.getBoundingClientRect(), shift = 0;
        if (r.right > area.right - 12) shift = area.right - 12 - r.right;
        if (r.left + shift < area.left + 12) shift = area.left + 12 - r.left;
        preview.style.marginLeft = shift + "px";
      }
      a.addEventListener("pointerenter", place);
      a.addEventListener("focus", place);
    });

    var queued = false;
    function schedule() {
      if (queued) return;
      queued = true;
      requestAnimationFrame(function () { queued = false; update(); });
    }
    addEventListener("scroll", schedule, { passive: true });
    addEventListener("resize", function () { measure(); placeMarker(); schedule(); });
    if (document.fonts) document.fonts.ready.then(function () { measure(); schedule(); });
    addEventListener("load", function () { measure(); schedule(); });
    measure();
    update();
  }

  document.addEventListener("DOMContentLoaded", function () {
    var theme = document.querySelector(".theme-toggle");
    if (theme) theme.addEventListener("click", function () { toggleTheme(theme); });

    [["sidebar", "#sidebar .panel-toggle"]].forEach(function (p) {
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

// Each section of a page with the content that follows its heading, up to
// the next heading.
#let sections-in(it) = {
  // Sequences, set rules and included files nest the page's content; spread
  // them out so that headings from every included file sit side by side.
  let spread(c) = {
    if type(c) != content { () }
    else if c.has("children") { c.children.map(spread).flatten() }
    else if c.has("child") { spread(c.child) }
    else { (c,) }
  }
  let items = spread(it)
  if items.any(c => c.func() == heading) {
    let out = ()
    let current = none
    let rest = ()
    for c in items {
      if c.func() == heading and c.depth >= 2 {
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
  for c in items {
    if c.has("body") {
      let found = sections-in(c.body)
      if found.len() > 0 { return found }
    }
  }
  ()
}

// A paragraph as it appears in a preview. Margin notes, boxes and figures
// are left out, since their labels belong to the page itself.
#let preview-text(c) = {
  if type(c) != content { return c }
  if c.func() in (metadata, html.elem, html.frame, (context none).func()) or c.has("label") { return none }
  if c.has("children") { return c.children.map(preview-text).join() }
  if c.func() == par { return preview-text(c.body) }
  c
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
      current.push(preview-text(c))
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
  // Each segment's width follows the length of its section's text, so the
  // bar is laid out once and never shifts after the page loads.
  let lengths = sections.map(((h, rest)) => rest.map(plain).join(default: "").len())
  let total = lengths.sum()
  html.elem("nav", attrs: (class: "reading-progress", "aria-label": "Sections of this page"), {
    for (n, (h, rest)) in sections.enumerate() {
      let grow = calc.max(lengths.at(n), total * 0.04)
      html.elem("a", attrs: (class: "progress-segment", href: "#" + slug(h.body), style: "flex-grow: " + str(calc.round(grow))), {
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
  #show heading: it => context {
    let id = slug(it.body)
    // Chapters and sections show their number: "Chapter 1", "1.1".
    let number = if it.numbering != none { (it.numbering)(..counter(heading).get()) } else { none }
    html.elem("h" + str(it.level + 1), attrs: (id: id))[
      #if number != none {
        if it.level == 1 { html.elem("span", attrs: (class: "chapter-label"), [Chapter #number]) }
        else { html.elem("span", attrs: (class: "heading-number"), number) }
      }#it.body#html.elem("a", attrs: (class: "anchor", href: "#" + id, "aria-label": "Link to this section"))[\#]
    ]
  }
  #html.script(shell-script)
  #html.elem("link", attrs: (rel: "stylesheet", href: versioned("style.css")))
  #sidebar(current, body)
  #html.elem("main", { reading-progress(body); body })
]
