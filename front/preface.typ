#import "../template/style.typ": hard, signature

= Preface

== About This Book

The P versus NP problem asks whether every problem whose answer can be checked quickly can also be solved quickly. It is the most important open question in theoretical computer science, and it has stood unanswered for more than fifty years. In 1979, Leslie Valiant asked the same kind of question about polynomials: if a polynomial is easy to describe, is it also easy to compute using only addition and multiplication? This is the VP versus VNP problem. In November 2026, Anthropic and OpenAI each published a proof that the answer is no. This book explains both proofs.

The book is in four parts. Part I sets out the question and the ideas that both proofs share. Parts II and III go through the Anthropic and OpenAI proofs in full, following the original papers closely and filling in the steps they leave out. Part IV holds the background material, from counting and probability to fields and tensors. The main text refers to it wherever it is needed, so you can look up only what you do not already know.

== Prerequisites

The reader is assumed to be comfortable with elementary algebra. Everything else the proofs depend on, including the necessary discrete mathematics, linear algebra and theory of computation, is covered in Part IV. The main text points to the relevant entry whenever a new idea is used.

What the book does ask for is time and care. The ideas build on one another, and the later chapters depend on almost everything before them.

== Exercises

Each chapter ends with a set of exercises. Some check the definitions and arguments of the chapter. Others carry its ideas further than the text has room to, and a few of these are difficult; they are marked #hard.

Much of my own understanding of this material came from problems like these, and I have chosen the exercises with that in mind. Worked solutions to all of them are given at the end of the book.

== Copy This Book

You're welcome to share this book with anyone, in print or online, as long as you credit it and leave it unchanged. Please don't sell copies of it. Quoting short passages in your own work is fine too.

The book is released under the Creative Commons Attribution-NonCommercial-NoDerivatives 4.0 International licence (CC BY-NC-ND 4.0).

== Caveat Lector!

This book has been written with a lot of care. Despite every effort, some errors will have found their way into it. I would be grateful to hear of any, so that they can be corrected for later readers. Errors can be reported at #link("https://github.com/TFM-HITESH/vp-ne-vnp")[github.com/TFM-HITESH/vp-ne-vnp].

#signature[— Hitesh Shivkumar, December 2026]
