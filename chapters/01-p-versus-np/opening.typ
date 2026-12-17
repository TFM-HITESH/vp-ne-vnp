// Chapter 1 opens with Gödel's letter to von Neumann.
#import "../../template/style.typ": *
#import "figures.typ": *

#side(timeline)
In 1930, at a conference in Königsberg, a young logician named Kurt Gödel announced a result that unsettled mathematics. He had shown that there are true mathematical statements that can never be proved (#link(<box-godel>)[Box~1.1]). One of the first people to understand what he had shown was John von Neumann. In the years that followed the two became colleagues at the Institute for Advanced Study in Princeton. Gödel stayed with logic. Von Neumann moved into physics and economics, and after the war into the design of electronic computers, including the machine built at the Institute itself. In the summer of 1955 he was found to have cancer. The following March, Gödel wrote to him. The letter opens with Gödel's sympathy and his hope that a new treatment was working. He had heard from others that von Neumann was feeling stronger, and so he goes on to put a mathematical problem to him.

#aside-box[Box 1.1 #hgap(0.4em) Gödel's 1930 result][
  Mathematics is built from a small set of starting assumptions, called _axioms_, together with fixed rules for drawing conclusions from them. A proof is a chain of such conclusions. For a long time it was hoped that every true statement could, at least in principle, be reached in this way. Gödel showed that it cannot.

  He did this by writing down a statement of arithmetic that says, in effect, "This statement cannot be proved." Now suppose, for a moment, that it could be proved. Then mathematics would have proved something false, which should never happen. So it cannot be proved, and that is exactly what it says about itself. The statement is true, and yet it has no proof.

  Adding more axioms does not help. Whatever axioms are chosen, the same idea produces a new statement of this kind.
] <box-godel>
