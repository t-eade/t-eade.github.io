---
layout: single
title: Category Theory
permalink: /category-theory/
toc: true
toc_sticky: true
---

<!-- <figure class="diagram">
<img
src="{{ '/assets/diagrams/svg/diagram.svg' | relative_url }}"
alt="Description"
class="diagram-small">
</figure> -->

## Why Categories?
*"Who? What? Where? When? Why? How?"* I believe this is the checklist drilled into a lot of students from a young age with the intention
of shaping how they process new information. So let's apply these questions to category theory.

The who, where and when are pretty easy. Category theory was introduced in the 1940s by Samuel Eilenberg and Saunders Mac Lane,
working in the United States, initially to make sense of "natural" constructions in algebraic topology and homological algebra
(see [here](https://en.wikipedia.org/wiki/Category_theory#Historical_notes)). Their original version was 
far less polished than what is taught today.

Emmy Noether, a major influence on Mac Lane, championed the idea that understanding a mathematical structure means understanding the 
maps that preserve it. I think this gives us a good insight into the *why*. By using category theory, we can study the
structure of, say, groups by analysing their homomorphisms instead of the groups' elements directly. It also lets us define familiar
constructions, such as products and quotients of groups, purely in terms of homomorphisms. The same approach works for rings, 
modules, vector spaces, manifolds, vector bundles and more. This is what makes category theory such a potent tool.

Now we have only the what and the how left, and we explore both at length in the following sections. But for the sake of 
this introduction, here is the short version: 

> A category consists of a collection of objects and, for each pair of objects,
> a set of morphisms between them, together with an associative way of composing morphisms and an identity morphism for
> each object. Often the morphisms are structure-preserving functions, but they need not be.

Throughout this page, I will mainly draw on three sources. Paolo Aluffi's [*Algebra: Chapter 0*](https://books.google.co.uk/books?id=deWkZWYbyHQC&source=gbs_navlinks_s) 
gives a brief introduction to the category theory needed for algebra. Ravi Vakil's [*The Rising Sea*](https://www.jstor.org/stable/jj.30669912)
goes further, since category theory plays a much larger role in algebraic geometry. Finally, Emily Riehl's 
[*Category Theory in Context*](https://emilyriehl.github.io/books/) is dedicated to category theory and has a much more 
detailed exposition on its origins in the first chapter.

## Categories
### Definition
First and foremost, we need to define what a category is.

<div class="definition" markdown="1">

**What is a Category?**

A category $\cat{C}$ consists of a collection of *objects*, denoted $\obj(\cat{C})$ and for any two objects 
$X,Y\in\cat C$ a set of *morphisms* $\Mor_{\cat C}(X,Y)$. For any $X,Y,Z\in\obj(\cat C)$, we must have an
associative operator 
 
$$
\circ:\Mor_{\cat C}(Y,Z)\times\Mor_{\cat C}(X,Y)\rightarrow\Mor_{\cat C}(X,Z)
$$

we call the *composition* operator. For each object $A\in\obj(\cat C)$, there is always an *identity* morphism 
$\id_A\in\Mor_{\cat C}(A,A)$ with 

$$
\id_A\circ f=f
$$

and

$$
g\circ\id_A=g
$$

for all $f\in\Mor_{\cat C}(X,A)$ and $g\in\Mor_{\cat C}(A,Y)$.

</div>

As Vakil notes in his book, what we have defined is actually called a *locally small category* and the more general 
definition allows for $\Mor(X,Y)$ to be a *class* or collection instead of a set. See [Riehl's book](https://emilyriehl.github.io/books/) 
for more details.

We typically denote a morphism $f\in\Mor_{\cat C}(X,Y)$ with 

$$
f:X\then Y
$$

for objects $X,Y\in\obj(\cat C)$. Often we will use $\cat C$ instead of $\obj(C)$ and drop the $\cat C$ for morphisms.
So we are left with $\Mor(X,Y)$ the set of morphisms for objects $X,Y\in\cat C$. Finally, we set 

$$
\End_{\cat C}(X):=\Mor_{\cat C}(X,X)
$$

and refer to elements of $\End_{\cat C}(X)$ as *endomorphisms* of $X$. As before, we sometimes drop the $\cat C$ when we
already know what category we are working in.

Notice that, from the definition given above, given a category $\cat C$ and object $X\in\cat C$ the identity
$\id_X\in\End(X)$ is unique. Indeed, if $f\in\End(X)$ is any other endomorphism satisfying the axioms of an identity, then

$$
\id_X=\id_X\circ f=f.
$$

For a given category $\cat C$, a morphism $f\in\Mor(X,Y)$ is said to be an *isomorphism* if there exists some morphism $g\in\Mor(Y,X)$
such that $g\circ f=\id_X$ and $f\circ g=\id_Y$. We allow 

$$
\Aut_{\cat C}(X)\subset\End_{\cat C}(X)
$$

to be the subset of isomorphisms of the object $X\in\cat C$, called the *automorphism group* of $X$.

### Examples

<div class="example" markdown="1">

**$\cat{Set}$**

Probably the most familiar and easiest to reconcile this concept with. The category $\cat{Set}$ has ordinary sets as its objects, and 
set functions as its morphisms.

</div>
