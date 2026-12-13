---
layout: content
title: "Power Set as a Ring"
description: "My solution to exercise III.2.3 in Aluffi's Algebra: Chapter 0: the power set ring of a set S is isomorphic to the ring of functions from S to Z/2Z."
tags: [rings, ring-isomorphisms, boolean-rings, power-sets, examples, exercises]
redirect_from: /algebra/2026/12/10/power-set-as-ring.html   # its URL before posts moved under /blog/
---

In this post, I will be going through my solution to an exercise in {% include cite.html key="aluffi" text="Aluffi's book" loc="Exercise III.2.3" %}. Paraphrasing, the question states: 

> Let $S$ be a set, consider the power set ring $\mathscr P(S)$ (set of subsets of $S$) and the ring $(\Z/2\Z)^S$. Prove that these two rings are isomorphic. 

The ring structure of $\mathscr P(S)$ is covered earlier in the book, but I will include it here.

For $A,B\in\mathscr P(S)$ define

$$
A+B:=A\triangle B=(A\setminus B)\cup(B\setminus A),\qquad A\cdot B:=A\cap B.
$$

<figure class="diagram-figure">
<img
src="{{ '/assets/diagrams/svg/posts/sym-diff.svg' | relative_url }}"
alt="Venn diagram of two overlapping sets with the symmetric difference shaded."
class="diagram-medium">
</figure>

A Venn diagram with $n$ circles shows every way a point can lie in or out of $n$ sets, so two expressions
in $n$ sets are equal exactly when they shade the same regions. We use this to check the ring axioms.

*Addition.* Swapping $A$ and $B$ does not change the first diagram, so $\triangle$ is commutative. For
associativity, both $(A\triangle B)\triangle C$ and $A\triangle(B\triangle C)$ consist of the points lying
in an odd number of $A,B,C$:

<figure class="diagram-figure">
<img
src="{{ '/assets/diagrams/svg/posts/triple-sym-diff.svg' | relative_url }}"
alt="Venn diagram of three overlapping sets with the symmetric difference of all three shaded."
class="diagram-medium">
</figure>

The empty set is the zero, since $A\triangle\emptyset=A$, and every element is its own negative, since
$A\triangle A=\emptyset$.

*Multiplication.* Intersection is associative and commutative, and $A\cap S=A$, so $S$ is the identity.

*Distributivity.* Both $A\cap(B\triangle C)$ and $(A\cap B)\triangle(A\cap C)$ are the points of $A$
lying in exactly one of $B$ and $C$:

<figure class="diagram-figure">
<img
src="{{ '/assets/diagrams/svg/posts/int-distributivity.svg' | relative_url }}"
alt="Venn diagram of three overlapping sets with the points of A lying in exactly one of B and C shaded."
class="diagram-medium">
</figure>

Hence, $(\mathscr P(S),\triangle,\cap)$ is a commutative ring. It is unusual in two ways: $A\cdot A=A$ for every
$A$, and $A+A=0$, so it has characteristic $2$.

Now consider $(\Z/2\Z)^S$, the set of functions from $S$ into $\Z/2\Z$. It is easy to see that $(\Z/2\Z)^S$ inherits a ring structure from $\Z/2\Z$, as we may simply define 

$$
(\phi+\psi)(a):=\phi(a)+\psi(a),\qquad (\phi\cdot\psi)(a):=\phi(a)\cdot\psi(a)
$$

for any $a\in S$ and $\phi,\psi\in(\Z/2\Z)^S$. Its zero and identity are the constant functions with values $[0]$ and $[1]$.

Interestingly, there exists a ring isomorphism between $(\mathscr P(S),\triangle,\cap)$ and $((\Z/2\Z)^S,+,\cdot)$. Let $\chi:\mathscr P(S)\then(\Z/2\Z)^S$ be defined by 

$$
\chi(A)(a)=\begin{cases}[0] & a\notin A\\ [1] & a\in A\end{cases}
$$

for any $A\in\mathscr P(S)$. We will first show that $\chi$ is a ring homomorphism. If $A,B\in\mathscr P(S)$ and $a\in S$, then 

$$
\chi(A+B)(a)=\begin{cases}[0] & a\in A\cap B\text{ (or } a\notin A\text{ and }a\notin B),\\ [1] & a\in A\text{ and }a\notin B\text{ (or }a\notin A\text{ and }a\in B).\end{cases}
$$

We will show that $\chi(A+B)=\chi(A)+\chi(B)$ pointwise. See that if $a\in A\cap B$ *or* $a\notin A$ and $a\notin B$, then in both cases $\chi(A)(a)=\chi(B)(a)$ and so 

$$
(\chi(A)+\chi(B))(a)=2\cdot\chi(A)(a)=[0]=\chi(A+B)(a).
$$

Now suppose that $a\in A$ and $a\notin B$ *or* $a\notin A$ and $a\in B$. From this, we have $\chi(A)(a)=[1]$ and $\chi(B)(a)=[0]$ or vice versa. In either case, 

$$
(\chi(A)+\chi(B))(a)=[1]+[0]=[1]=\chi(A+B)(a).
$$

For multiplication, note that in $\Z/2\Z$ a product is $[1]$ exactly when both factors are $[1]$. Hence, $\chi(A\cap B)(a)=[1]$ if and only if $a\in A$ and $a\in B$ if and only if $\chi(A)(a)=\chi(B)(a)=[1]$ if and only if $(\chi(A)\chi(B))(a)=[1]$, phew! Since both sides only take the values $[0]$ and $[1]$, $\chi(A\cdot B)=\chi(A)\chi(B)$.

All we need to show now is that $\chi(S)$ is equal to the constant function from $S$ to $\Z/2\Z$ with value $[1]$. Indeed, $\chi(S)(a)=[1]$ for all $a\in S$, so $\chi$ sends the identity in $\mathscr P(S)$ to the identity in $(\Z/2\Z)^S$. Thus, $\chi$ is a ring homomorphism.

For injectivity, suppose $\chi(A)=\chi(B)$ for $A,B\in\mathscr P(S)$. This tells us that $a\in A$ if and only if $a\in B$, hence $A=B$. For surjectivity, consider a function $\phi\in(\Z/2\Z)^S$, then we may construct a subset $A\subseteq S$ as 

$$
A:=\{a\in S\;|\;\phi(a)=[1]\}
$$

which clearly satisfies $\chi(A)=\phi$. Thus, $\chi$ is bijective.

Hence, $\chi$ is a ring isomorphism and $\mathscr P(S)\cong (\Z/2\Z)^S$.
