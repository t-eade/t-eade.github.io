---
title: "Algebra"
description: "Notes on algebra, following Paolo Aluffi's Algebra: Chapter 0."
layout: single
permalink: /algebra/
note_collections: [groups, rings]   # a card for each, in this order
classes: wide   # no table of contents gutter, so the cards get the full width
mathjax: false   # no maths on this page; delete this line if it gains some
---
For sections on this page, the main source for information will be Paolo Aluffi's {% include cite.html key="aluffi" style="title" %}. This has been my favourite book on algebra so
far as it goes into significant technical detail for every topic covered. It also incorporates a more categorical point
of view, which is something I have been trying to add to my own perception of this subject.

The symbols and conventions used in these notes are listed on the [notation page](/notation/).

{% comment %}
  The landing page for the algebra collections: a card for each collection in note_collections:,
  made by _includes/home/sections.html from its index page (the page with that collection:). The
  home page's Algebra card counts the notes of all of them together.
{% endcomment %}
{%- assign algebra_urls = "" | split: "" -%}
{%- for c in page.note_collections -%}
  {%- assign index_page = site.pages | where: "collection", c | first -%}
  {%- unless index_page %}{{ "note_collections: " | append: c | append: " has no index page (a page with collection: " | append: c | append: ")" | build_error }}{% endunless -%}
  {%- assign algebra_urls = algebra_urls | push: index_page.url -%}
{%- endfor -%}
{%- assign algebra_urls = algebra_urls | join: " " -%}
{% include home/sections.html groups=algebra_urls %}
