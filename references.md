---
title: "References"
description: "Every book and source cited in the notes and posts on this site."
permalink: /references/
mathjax: false   # no maths on this page; delete this line if it gains some
---

Every source cited in the notes and posts on this site. Each note and post also ends with a list of
the sources it cites.

<ul class="references__list references__list--all">
{%- assign refs_sorted = site.data.references | sort_natural: "author" -%}
{%- for ref in refs_sorted %}
  <li id="ref-{{ ref.key }}">{% include reference-entry.html ref=ref %}</li>
{%- endfor %}
</ul>
