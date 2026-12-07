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
of shaping how they process new information. Let us adopt this protocol, then.

The who, where and when are pretty easy. A quick Google search reveals that the first notion 
of a category was constructed during the 1940s in Poland by Samuel Eilenberg and Saunders Mac Lane and was initially introduced 
for the needs of homological algebra (see [here](https://en.wikipedia.org/wiki/Category_theory?googsrc=ai-uk#Historical_notes)).
However, their version was relatively unpolished when compared to what is taught today.

The renowned mathematician Emmy Noether, a teacher of Eilenberg, is stated to have realised that:

> *"Understanding a type of mathematical structure requires understanding the processes that preserve that structure."*

Which I believe gives us a good insight into the *why*. In that, using category theory, we can study the structure of,
let's say, groups by instead analysing group homomorphisms. The same may be applied to rings, modules, vector spaces, 
manifolds, vector bundles, etc. This is what makes category theory such a potent tool for studying 
mathematical structures.

Now we have only the what and the how left, which we explore at length in the following sections. But, for the sake of 
this introduction, the short version is that a category consists of two things: a collection of *objects* and, for 
any pair of objects, a set of *morphisms* (links, functions) between these objects that respect composition.

## Definition
<div class="definition" markdown="1">

**Definition of a Category**

</div>
