// Section 1.1: the ideas behind Gödel's problem.
#import "../../template/style.typ": *
#import "figures.typ": *

== Gödel's Problem

The problem in Gödel's letter is about proofs and their length. To follow it, we need to understand how a machine reads a proof, and how the length of a proof is measured.

=== Symbols

To a machine, a proof is simply a piece of text. This text is made up of characters from a few fixed groups:

#block(above: 1em, below: 1em, list(
  indent: 0.6em, body-indent: 0.6em, spacing: 0.45em,
  [letters, which stand for values (variables such as $x$ and $y$)],
  [digits, such as 0, 1 and 2],
  [signs, such as $+$, $-$ and $=$],
  [brackets],
  [logical signs, such as $and$ (and), $not$ (not) and $forall$ (for every)],
))

#par(first-line-indent: 0pt)[Whichever group a character comes from, it counts as one single unit of the text. Each such unit is called a *symbol* (#link(<def-symbol>)[Definition~1.1]).#margin-def("def-symbol")[Definition 1.1 #hgap(0.3em) Symbol][A *symbol* is a single character used in writing mathematics, such as a letter, a digit, a sign, a bracket or a logical sign.]]


=== Statements

Symbols on their own say nothing meaningful. Put together in the right way, however, they can express ideas, much as letters put together make words and sentences. To see how, let us look at a simple example.

We all know that adding zero to a number leaves it unchanged. For example, #box($5 + 0 = 5$), and #box($12 + 0 = 12$). It is common knowledge that this works for any number at all. Writing it out separately for every number would be pointless, since there are infinitely many of them. What we need is one general way to say it. Mathematicians do this by letting a letter, such as $x$, stand in for any possible number, and writing
#vgap(0.2em)
$ forall x thin (x + 0 = x). $
#vgap(0.2em)
#par(first-line-indent: 0pt)[The sign $forall$ is short for "for every". Put into words, the line means "for every $x$, $x$ plus 0 equals $x$". That is, whatever value $x$ takes, adding 0 to it gives back $x$. A line like this, which makes a definite claim that is either true or false, is called a *statement* (#link(<def-statement>)[Definition~1.2]).#margin-def("def-statement")[Definition 1.2 #hgap(0.3em) Statement][A *statement* is a claim, written in the symbols of mathematics, that is either true or false.]]


=== Axioms and Proofs

Some statements are so basic that everyone agrees to accept them without argument. One example is that the order in which two numbers are added does not matter, so that #box($x + y = y + x$) for any numbers $x$ and $y$. Statements like this, accepted as true from the start, are called *axioms* (#link(<def-axiom>)[Definition~1.3]).#margin-def("def-axiom")[Definition 1.3 #hgap(0.3em) Axiom][An *axiom* is a statement that is accepted as true without proof and serves as a starting point for proving other statements.] Each branch of mathematics rests on a small set of them.

However, most statements are not so simple. A mathematician might write down a new statement that could be true or false. Until we know which, the statement is of little use. What makes it valuable is knowing whether it is true, and the only way to settle that is to give it a *proof* (#link(<def-proof>)[Definition~1.4])#margin-def("def-proof")[Definition 1.4 #hgap(0.3em) Proof][A *proof* of a statement is a sequence of statements that starts from axioms, in which each statement follows from earlier ones by a fixed rule of logic, and which ends with the statement being proved.].

It helps to think of a proof as a journey with a fixed starting point and a fixed destination. The destination is the statement we want to prove. The starting point is the set of axioms we have agreed to accept. To bridge the gap, we move forward in small steps, where each step is a new statement. Initially, the steps are built from the axioms alone. Later, the axioms and the steps built so far are combined to move closer to the destination. Each new statement must be constructed using a rule of logic#margin-note[A *rule of logic* is a fixed method for building a new statement out of statements we already have. Such rules are chosen with care. Applied to true statements, they can only ever produce true ones, which is why a proof is no less certain than the axioms it starts from.

The rule used most often runs as follows. If $A$ is true, and "if $A$, then $B$" is true, then $B$ is true.

For example, from "it is raining" and "if it is raining, the ground is wet", we may conclude that the ground is wet.], so that it rests only on what came before. If every step is validly constructed, anyone who follows the proof to the end has no choice but to accept its conclusion.

Let us look at an example to make this concrete. We will prove that #box($0 + x = x$) for every number $x$. At first sight this may look like nothing new, since Axiom~1 below already says that #box($x + 0 = x$). But the two statements are not the same. In #box($x + 0$) the 0 is the second term, while in #box($0 + x$) it is the first, and the axioms say nothing directly about the second case. So #box($0 + x = x$) has to be proved.

#example-box[Example 1.1 #hgap(0.4em) Proving that $0 + x = x$][
  *To prove.* For every number $x$, #box($0 + x = x$).
  #vgap(0.5em)
  *Axioms used.*
  #bullets(
    [Axiom 1. For every number $x$, #box($x + 0 = x$).],
    [Axiom 2. For all numbers $x$ and $y$, #box($x + y = y + x$).],
  )
  #vgap(0.5em)
  *Proof.*
  #proof-steps(
    ([$0 + x = x + 0$], [by Axiom 2, taking $y$ to be 0]),
    ([$x + 0 = x$], [by Axiom 1]),
    ([$0 + x = x$], [from steps 1 and 2, by a rule of logic]),
  )
  #vgap(0.5em)
  Hence #box($0 + x = x$) for every number $x$.
]

Real proofs are rarely this short. They usually draw on a larger set of axioms, and their steps seldom follow one another in a simple order. Along the way, a proof often establishes smaller statements of its own, which are then combined with the axioms and with one another to reach the goal. The finished proof looks less like a single path and more like a web, with many threads that come together only at the end.




=== Length

#margin-def("def-length")[Definition 1.5 #hgap(0.3em) Length][The *length* of a statement or proof is the number of symbols it contains.]An important part of Gödel's question has to do with how long or short a proof is. Before turning to it, we need a precise way to measure the size of a statement or a proof. The simplest way to tell a short proof from a long one is to count the total number of symbols it uses. A proof with fewer symbols is shorter, and one with more symbols is longer. This count is called the *length* (#link(<def-length>)[Definition~1.5]). It works just like the length of a word, which is the number of letters the word contains. Figure~1.1 shows that the statement #box($forall x thin (x + 0 = x)$) from earlier has nine symbols.


#side-figure(symbols-figure, [To measure a statement, write it out and count its symbols. The statement #box($forall x thin (x + 0 = x)$) has length 9. Proofs are measured by counting in the same way.])

The length of a proof is found in the same way. It is simply the sum of the lengths of all the statements it contains. A short proof might run to a hundred symbols, and a long one to millions.

In practice, proofs in books and papers are rarely given in full. Their authors leave out steps that an experienced mathematician can supply without difficulty. In this book, however, the length of a proof means the length of the complete proof, with every step shown.
