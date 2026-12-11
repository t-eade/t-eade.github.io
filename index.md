---
layout: single
title: Mathematical Journey
description: "A public notebook of my study of algebra, geometry and category theory, written as I learn."
permalink: /
start_here: /category-theory/category-theory-basics/   # the "Start here" card: any page's permalink
classes: wide   # no table of contents gutter, so the cards get the full width
mathjax: false   # no maths on this page; delete this line if it gains some
---

{% comment %}
  Everything below the welcome is generated: the includes in _includes/home/ explain where each part
  comes from. "Currently reading" lists the sources with reading: true in _data/references.yml.
{% endcomment %}

<div class="home-welcome" markdown="1">

Welcome to my mathematical notebook. This is a public record of my study of algebra, geometry and
category theory, written as I learn it, mostly while working through textbooks. Most pages are
learning notes rather than polished expositions, and many are unfinished: the badge on each note says
how far along it is.

</div>

{% include home/start-here.html %}

{% include home/sections.html %}

<div class="home-columns">
<section class="home-column" markdown="1">

## Recently updated

{% include home/recent.html limit=5 %}

</section>
{% include home/reading.html %}
</div>
