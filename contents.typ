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
      (number: "2", title: "Polynomials and Arithmetic Circuits"),
      (number: "3", title: "The Determinant and the Permanent"),
      (number: "4", title: "VP and VNP"),
      (number: "5", title: "Why Lower Bounds Are Hard"),
      (number: "6", title: "What a Small Circuit Leaves Behind"),
      (number: "7", title: "Tensors as Networks of Wires"),
    ),
  ),
  (
    number: "II",
    title: "Anthropic’s Proof",
    chapters: (
      (number: "8", title: "The Statement and the Plan"),
      (number: "9", title: "Spectral Points and Prices"),
      (number: "10", title: "The Flat Case"),
      (number: "11", title: "The Contracting Case I"),
      (number: "12", title: "The Contracting Case II"),
      (number: "13", title: "Extensions"),
    ),
  ),
  (
    number: "III",
    title: "OpenAI’s Proof",
    chapters: (
      (number: "14", title: "The Statement and the Hinge"),
      (number: "15", title: "When Wire Cannot Be Saved"),
      (number: "16", title: "When Wire Can Be Saved"),
      (number: "17", title: "The Boundary Lemma"),
      (number: "18", title: "Two Proofs Side by Side"),
      (number: none, title: "Epilogue: From VP != VNP to P versus NP"),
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
