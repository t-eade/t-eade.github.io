---
layout: content
title: Category Theory Basics
permalink: /category-theory/category-theory-basics/
toc: true
toc_sticky: true
excerpt: "Definitions, examples and constructions, following Aluffi, Vakil and Riehl."
status: in-progress
last_modified_at: 2026-12-13
changes:
  - date: 2026-12-12
    note: Stated the associativity and subcategory conditions in full, and completed the proof for isomorphisms of groups
  - date: 2026-12-09
    note: Added posets and the subcategory definition
order: 1
---

<!-- <figure class="diagram-figure">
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
(see the [historical notes on Wikipedia](https://en.wikipedia.org/wiki/Category_theory#Historical_notes)). Their original version was 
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

Throughout this page, I will mainly draw on three sources. Paolo Aluffi's {% include cite.html key="aluffi" style="title" %} 
gives a brief introduction to the category theory needed for algebra. Ravi Vakil's {% include cite.html key="vakil" style="title" %}
goes further, since category theory plays a much larger role in algebraic geometry. Finally, Emily Riehl's 
{% include cite.html key="riehl" style="title" %} is dedicated to category theory and has a much more 
detailed exposition on its origins in the first chapter.

## Categories
### Definition
First and foremost, we need to define what a category is.

<div class="definition" id="def-category" data-title="Category" markdown="1">

A category $\cat{C}$ consists of a collection of *objects*, denoted $\obj(\cat{C})$ and for any two objects 
$X,Y\in\obj(\cat C)$ a set of *morphisms* $\Mor_{\cat C}(X,Y)$. For any $X,Y,Z\in\obj(\cat C)$, we must have an
operator 
 
$$
\circ:\Mor_{\cat C}(Y,Z)\times\Mor_{\cat C}(X,Y)\rightarrow\Mor_{\cat C}(X,Z)
$$

we call the *composition* operator, which is associative: for any $W,X,Y,Z\in\obj(\cat C)$ and $f\in\Mor_{\cat C}(W,X)$, $g\in\Mor_{\cat C}(X,Y)$ and
$h\in\Mor_{\cat C}(Y,Z)$,

$$
h\circ(g\circ f)=(h\circ g)\circ f.
$$

For each object $A\in\obj(\cat C)$, there is always an *identity* morphism 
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
definition allows for $\Mor(X,Y)$ to be a *class* or collection instead of a set. See {% include cite.html key="riehl" text="Riehl's book" %} 
for more details.

We typically denote a morphism $f\in\Mor_{\cat C}(X,Y)$ with 

$$
f:X\then Y
$$

for objects $X,Y\in\obj(\cat C)$. Often we will use $\cat C$ instead of $\obj(\cat C)$ and drop the $\cat C$ for morphisms.
So we are left with $\Mor(X,Y)$ the set of morphisms between objects $X,Y\in\cat C$. Finally, we set 

$$
\End_{\cat C}(X):=\Mor_{\cat C}(X,X)
$$

and refer to elements of $\End_{\cat C}(X)$ as *endomorphisms* of $X$. As before, we sometimes drop the $\cat C$ when we
already know what category we are working in.

Notice that, from the definition given above, for a category $\cat C$ and object $X\in\cat C$, the identity
$\id_X\in\End(X)$ is unique. Indeed, if $f\in\End(X)$ is any other endomorphism satisfying the properties of an identity, then

$$
\id_X=\id_X\circ f=f.
$$

<span id="def-isomorphism"></span>For a given category $\cat C$, a morphism $f\in\Mor(X,Y)$ is said to be an *isomorphism* if there exists some morphism $g\in\Mor(Y,X)$
such that $g\circ f=\id_X$ and $f\circ g=\id_Y$. We let 

$$
\Aut_{\cat C}(X)\subseteq\End_{\cat C}(X)
$$

be the subset of isomorphisms on the object $X\in\cat C$ to itself. This is a group under composition. Composition is
associative by definition, and $\id_X$ is an isomorphism (it is its own inverse). If $f,g\in\Aut(X)$ have inverses $f'$
and $g'$, then $f'\circ g'$ is an inverse of $g\circ f$ by associativity, and $f$ is an inverse of $f'$, so
$\Aut(X)$ is closed under composition and inverses. We call it the *automorphism group* of $X$.

<div class="definition" id="def-subcategory" data-title="Subcategory" markdown="1">

A category $\cat{A}$ is a *subcategory* of some category $\cat B$ if $\obj(\cat A)$ is a subcollection of $\obj(\cat B)$ and for any $X,Y\in\cat A$ we have

$$
\Mor_{\cat A}(X,Y)\subseteq\Mor_{\cat B}(X,Y),
$$

such that $\id_X\in\Mor_{\cat A}(X,X)$ for every $X\in\cat A$, and $g\circ f\in\Mor_{\cat A}(X,Z)$ whenever
$f\in\Mor_{\cat A}(X,Y)$ and $g\in\Mor_{\cat A}(Y,Z)$.

The subcategory $\cat A$ is *full* if

$$
\Mor_{\cat A}(X,Y)=\Mor_{\cat B}(X,Y).
$$

</div>

### Examples

<div class="example" id="ex-cat-set" data-title="Category of Sets" markdown="1">

Probably the most familiar and easiest to reconcile this concept with. The category $\cat{Set}$ has ordinary sets as its objects, and 
set functions as its morphisms. Clearly, it is a category as every set $X\in\cat{Set}$ has endomorphism 

$$
\id_X:X\then X
$$

given by $\id_X(x)=x$ for all $x\in X$, which is the identity on $X$. 

For any sets $X,Y,Z$, and set functions 
$f\in\Mor_{\cat{Set}}(X,Y)$ and $g\in\Mor_{\cat{Set}}(Y,Z)$, their composition, given by 

$$
\begin{split}
    g\circ f:X&\longrightarrow Z\\ x&\longmapsto g(f(x)),
\end{split}
$$

is a morphism in $\Mor_{\cat{Set}}(X,Z)$. Associativity of $\circ$ is easy to verify as for any functions $f,g,h$,[^assoc-set] 

$$
\begin{equation}
(h\circ(g\circ f))(x)=h(g(f(x)))=((h\circ g)\circ f)(x).
\label{eq:assoc-set}
\end{equation}
$$

</div>

[^assoc-set]: Here $f\in\Mor_{\cat{Set}}(W,X)$, $g\in\Mor_{\cat{Set}}(X,Y)$ and $h\in\Mor_{\cat{Set}}(Y,Z)$, and the equation holds for every $x\in W$.

This is a nice, easy example to wrap your head around. In this category, the {% include term.html key="isomorphism" text="isomorphisms" %} are precisely the bijections between sets, so two sets are isomorphic exactly when they have the same cardinality.

<div class="example" id="ex-cat-grp" data-title="Category of Groups" markdown="1">

The category $\cat{Grp}$ has as objects all groups, and for groups $G,H$ the morphisms are the group homomorphisms:

$$
\begin{split}
    \Hom_{\cat{Grp}}(G,H)&:=\Mor_{\cat{Grp}}(G,H)\\&=\{\phi:G\then H\,|\,\phi(ab)=\phi(a)\phi(b),\forall a,b\in G\}.
\end{split}
$$

Composition is the usual composition of functions. This is well-defined because a composite of homomorphisms is again 
a homomorphism, and the identity function $\id_G$ (for group $G$) is a homomorphism, so it serves as the identity morphism.
Associativity is inherited from associativity of composition of functions $\eqref{eq:assoc-set}$.

We write $\Hom$ instead of $\Mor$ to emphasise that the morphisms are structure-preserving maps. We will do the same 
for rings, modules, vector spaces and so on.

Recall that a morphism $f:X\then Y$ in a category is an [isomorphism](#def-isomorphism) if there is a morphism $g:Y\then X$ with $g\circ f=\id_X$ 
and $f\circ g=\id_Y$. In $\cat{Grp}$, the isomorphisms are exactly the bijective homomorphisms.

<details class="proof" markdown="1">
<summary>Proof</summary>

If $\phi:G\then H$ is a bijective homomorphism, its inverse function is again a homomorphism: for $a,b\in H$,

$$
\begin{split}
    \phi\inv(ab)&=\phi\inv(\phi(\phi\inv(a))\cdot\phi(\phi\inv(b)))\\&=\phi\inv(\phi(\phi\inv(a)\phi\inv(b)))\\&=\phi\inv(a)\phi\inv(b).
\end{split}
$$

So $\phi\inv$ is a morphism of $\cat{Grp}$ and is an inverse of $\phi$. Conversely, if $\phi$ has an inverse morphism
$\psi:H\then G$, then $\psi$ is in particular an inverse function of $\phi$, so $\phi$ is bijective.

</details>

This is a special feature of algebraic structures. We will see later that a bijective morphism need not be an isomorphism.

</div>

Note that every group has an underlying set, and every homomorphism is in particular a function between these sets,
so we may regard $\Hom_{\cat{Grp}}(G,H)$ as a subset of all the functions $G\then H$. However, $\cat{Grp}$ is *not* a
subcategory of $\cat{Set}$: an object of $\cat{Grp}$ is a set *together with* a group structure, not just a set. Later on,
the language of functors will allow us to make this precise.

The group structure is already part of each object, but the *morphisms* are what see it: a function $G\then H$ is a morphism 
of $\cat{Grp}$ precisely when it respects the group operations. This is a first hint that, in category theory, mathematical 
structures are characterised by the way they map to one another.

<div class="example" id="ex-cat-poset" data-title="Posets as Categories" markdown="1">

Let $(S,\leq)$ be a partially ordered set. This means that $\leq$ represents a relation on $S$ that is

 - reflexive: For any $a\in S$, we have $a\leq a$.
 - transitive: For all $a,b,c\in S$, if $a\leq b$ and $b\leq c$ then $a\leq c$.
 - antisymmetric: Whenever $a\leq b$ and $b\leq a$, we have $a=b$.

We are actually able to view this structure through the lens of category theory. The objects of the category representing $(S,\leq)$ are simply the elements of $S$. For each $a,b\in S$, we define $\Mor(a,b)$ to be the empty set $\emptyset$ if $a\nleq b$ and $\\{(a,b)\\}$ if $a\leq b$. 

Now suppose we have objects $a,b,c\in S$ with $a\leq b$ and $b\leq c$, then the morphisms $(a,b)$ and $(b,c)$ exist. We define their composition to be $(a,c)\in\Mor(a,c)$ which also exists due to $\leq$ being transitive. This composition is trivially associative as every set of morphisms has at most one element.

Important to note is that, with respect to these definitions, $(a,a)\in\Mor(a,a)$ exists by the reflexivity of $\leq$ and acts as the identity on $a$. Thus, the information determining $(S,\leq)$ may be encoded into the language of categories.

Notice that in this example, we never actually use the antisymmetry property. If we exclude that condition, then $(S,\leq)$ becomes a preordered set and everything above still holds. What antisymmetry guarantees is that if any two objects in our category are isomorphic, then they are equal.

</div>

We will give a few more important examples before moving on to exercises.

<div class="example" id="ex-cat-list" data-title="More examples" markdown="1">

 - $\cat{Ab}$: Abelian groups with group homomorphisms. This is a {% include term.html key="full-subcategory" %} of $\cat{Grp}$.
 - $\cat{Ring}$: Rings with ring homomorphisms. Also important is the category $\cat{CRing}$ of commutative rings, a full subcategory of $\cat{Ring}$.
 - $\cat{Vect}_k$: Vector spaces over a field $k$, where the morphisms between spaces are linear maps. The isomorphisms are the invertible linear maps.
 - $\cat{Mod}_R$: Modules over a ring $R$ with module homomorphisms. This generalises $\cat{Ab}$ (set $R=\Z$) and $\cat{Vect}_k$ (set $R=k$).
 - $\cat{Top}$: Topological spaces with continuous maps.
 - $\cat{TMan}$: Topological manifolds with continuous maps.
 - $\cat{Man}$: Smooth manifolds and smooth maps.

</div>

### Exercises

This section now rounds itself off with some exercises that I encourage you to complete before moving on.

<div class="exercise" id="exr-zposet" markdown="1">

Show how we may visualise $\Z$ with the typical $\leq$ relation as a category.

<details class="solution" id="sol-zposet" markdown="1">

<summary>Solution</summary>

Clearly, $\leq$ provides a {% include term.html key="poset" text="poset" %} (or more generally, a {% include term.html key="preorder" text="preorder" %}) structure on $\Z$, and thus $(\Z,\leq)$ may be viewed as a category as seen in our [example](#ex-cat-poset). The structure of morphisms in the category $(\Z,\leq)$ may be visualised as an ascending chain of arrows as shown in the figure below.

<figure class="diagram-figure" id="fig-zposet">
<img
src="{{ '/assets/diagrams/svg/category-theory/zposet-visual.svg' | relative_url }}"
alt="Visualisation of the set of integers as a poset category."
class="diagram-full">
</figure>

Morphisms like $-1\rightarrow2$ are established as the composition of all the arrows lying between the two numbers.

Admittedly, this is not a difficult exercise and is really here to establish visualising categories as a spread of objects with arrows between them representing morphisms.

</details>

</div>

<!--## Constructions

In this section, we will cover how we can use existing categories to construct new ones.-->
