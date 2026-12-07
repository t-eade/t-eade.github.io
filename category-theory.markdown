---
layout: single
title: Categories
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
*"Who? What? Where? When? Why? How?"* I believe this is the idiom drilled into a lot of students from a young age with the intention
of shaping how they process new information. So let's apply these questions to category theory.

The who, where and when are pretty easy. Category theory was introduced in the 1940s by Samuel Eilenberg and Saunders Mac Lane,
working in the United States, initially to make sense of "natural" constructions in algebraic topology and homological algebra
(see [here](https://en.wikipedia.org/wiki/Category_theory?googsrc=ai-uk#Historical_notes)). Their original version was 
far less polished than what is taught today.

Emmy Noether, who influenced Mac Lane, championed the idea that understanding a mathematical structure means understanding the 
maps that preserve it. I think this gives us a good insight into the *why*. By using category theory, we can study the
structure of, say, groups by analysing their homomorphisms instead of the groups' elements directly. The same may be 
applied to rings, modules, vector spaces, manifolds, vector bundles, etc. This is what makes category theory such a 
potent tool for studying mathematical structures.

Now we have only the what and the how left, and we explore at length in the following sections. But, for the sake of 
this introduction, here is the short version: 

> A category consists of a collection of objects and, for each pair of objects,
> a set of morphisms between them, together with an associative way of composing morphisms and an identity morphism for
> each object. Often the morphisms are structure-preserving functions, but they need not be.

Throughout this page, I will mainly draw on two sources. Paolo Aluffi's [*Algebra: Chapter 0*](https://books.google.co.uk/books?id=deWkZWYbyHQC&source=gbs_navlinks_s) 
gives a brief introduction to the category theory needed for algebra. Ravi Vakil's [*The Rising Sea*](https://www.jstor.org/stable/jj.30669912)
goes further, since category theory plays a much larger role in algebraic geometry.

## Definition
<div class="definition" markdown="1">

**Definition of a Category**

</div>
