---
layout: single
title: Mathematical Journey
description: "A public notebook recording my study of algebra, topology, differential geometry and algebraic geometry."
permalink: /
mathjax: false   # no maths on this page; delete this line if it gains some
---

A public notebook recording my study of algebra, topology, differential geometry and algebraic geometry.

## About

This site contains:

- Reading notes
- Expository articles
- Problem solutions
- Mathematical reflections

## Current Reading

- Aluffi - Algebra: Chapter 0
- Vakil - Foundations of Algebraic Geometry

## Explore

- [Blog](/blog/)
- [Category Theory](/category-theory/)
- [About](/about/)

## Recent Posts

{% for post in site.posts limit:5 %}
- [{{ post.title }}]({{ post.url | relative_url }})
{% endfor %}
