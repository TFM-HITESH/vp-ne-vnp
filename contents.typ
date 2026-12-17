// The book's contents, in reading order. A chapter with a `file` has been
// published; one without is planned and shown in the contents, but has no
// page yet. The website's sidebar is built from this list.

#let front = (
  (title: "Preface", file: "preface.html"),
)

#let parts = (
  (
    number: "I",
    title: "The Problem",
    chapters: (
      (number: "1", title: "P versus NP", file: "chapter-1.html"),
      (number: "2", title: "Arithmetic Circuits"),
      (number: "3", title: "The Permanent"),
      (number: "4", title: "VP and VNP"),
      (number: "5", title: "Lower Bounds"),
      (number: "6", title: "Rank"),
      (number: "7", title: "Tensors"),
    ),
  ),
  (
    number: "II",
    title: "Anthropic’s Proof",
    chapters: (
      (number: "8", title: "The Argument"),
      (number: "9", title: "Spectral Points"),
      (number: "10", title: "The Flat Case"),
      (number: "11", title: "The Contracting Case"),
      (number: "12", title: "Completing the Proof"),
      (number: "13", title: "Limits of the Method"),
    ),
  ),
  (
    number: "III",
    title: "OpenAI’s Proof",
    chapters: (
      (number: "14", title: "The Hinge"),
      (number: "15", title: "The Stretch Theorem"),
      (number: "16", title: "The Boundary"),
      (number: "17", title: "Replay"),
      (number: "18", title: "Two Proofs"),
      (number: none, title: "Epilogue"),
    ),
  ),
  (
    number: "IV",
    title: "Foundations",
    chapters: (
      (number: "A", title: "Sets, Functions and Counting"),
      (number: "B", title: "Growth of Functions"),
      (number: "C", title: "Proofs"),
      (number: "D", title: "Probability and Averages"),
      (number: "E", title: "Graphs and Expanders"),
      (number: "F", title: "Turing Machines and NP-Completeness"),
      (number: "G", title: "Diagonalization"),
      (number: "H", title: "Counting Problems and #P"),
      (number: "I", title: "Fields"),
      (number: "J", title: "Vector Spaces, Matrices and Rank"),
      (number: "K", title: "Eigenvalues"),
      (number: "L", title: "Tensors"),
      (number: "M", title: "Distances and Geometry"),
      (number: "N", title: "Limits and Border Complexity"),
      (number: "O", title: "Algebraic Curves and Residues"),
    ),
  ),
)
