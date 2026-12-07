---
layout: single
title: Mathematical Journey
permalink: /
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

## Explore

- [Blog](/blog/)
- [Algebra](/algebra/)
- [Geometry](/geometry/)
- [About](/about/)

## Recent Posts

{% for post in site.posts limit:5 %}
- [{{ post.title }}]({{ post.url | relative_url }})
{% endfor %}
