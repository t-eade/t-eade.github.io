---
title: "Geometry"
description: "Notes on algebraic and differential geometry."
layout: single
permalink: /geometry/
note_collections: [algebraic-geometry, differential-geometry]   # a card for each, in this order
classes: wide   # no table of contents gutter, so the cards get the full width
mathjax: false   # no maths on this page; delete this line if it gains some
---

{% comment %}
  The landing page for the geometry collections: a card for each collection in note_collections:,
  made by _includes/home/sections.html from its index page (the page with that collection:). The
  home page's Geometry card counts the notes of all of them together.
{% endcomment %}
{%- assign geometry_urls = "" | split: "" -%}
{%- for c in page.note_collections -%}
  {%- assign index_page = site.pages | where: "collection", c | first -%}
  {%- unless index_page %}{{ "note_collections: " | append: c | append: " has no index page (a page with collection: " | append: c | append: ")" | build_error }}{% endunless -%}
  {%- assign geometry_urls = geometry_urls | push: index_page.url -%}
{%- endfor -%}
{%- assign geometry_urls = geometry_urls | join: " " -%}
{% include home/sections.html groups=geometry_urls %}
