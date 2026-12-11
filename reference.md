---
layout: single
title: Reference
description: "The glossary, notation, sources and tags that the notes and posts share."
permalink: /reference/
classes: wide   # no table of contents gutter, so the cards get the full width
mathjax: false   # no maths on this page; delete this line if it gains some
---

{% comment %} The cards come from reference: in _data/navigation.yml. {% endcomment %}
{%- assign hub_urls = site.data.navigation.reference | map: "url" | join: " " -%}
{% include home/sections.html groups=hub_urls %}
