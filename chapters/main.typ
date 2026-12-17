// The chapters of the book, in reading order.
//
// Each chapter lives in its own folder (for example chapters/01-p-versus-np/)
// with one file per section, its figures, and later its exercises and
// solutions. A chapter is listed here once its text has been approved.
#import "../template/style.typ": *

// Main matter: chapters are numbered, as are their sections (1.1, 1.2, …);
// subsections carry titles only. Pages are numbered from 1 again.
#set heading(numbering: (..n) => if n.pos().len() <= 2 { numbering("1.1", ..n.pos()) })
#set page(numbering: "1")
#pagebreak(to: "odd", weak: true)
#counter(page).update(1)

#include "01-p-versus-np/chapter.typ"
