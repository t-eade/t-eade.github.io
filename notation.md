---
title: "Notation and Conventions"
permalink: /notation/
description: "What the symbols on this site mean, how to type them, and the standing conventions."
---

What the symbols on this site mean, the TeX that produces them, and the conventions I follow
throughout. Where a symbol or convention is defined on the site, its entry links there.

{% comment %}
  Generated from _data/notation.yml, which also generates the MathJax macros.
  The whole list is one HTML block, so kramdown leaves the TeX alone for MathJax.
{% endcomment %}
<div class="notation">
{%- for section in site.data.notation.sections %}
  {%- assign symbols = site.data.notation.entries | where: "section", section.id | where_exp: "e", "e.convention == nil" | sort_natural: "macro" %}
  {%- assign conventions = site.data.notation.entries | where: "section", section.id | where_exp: "e", "e.convention" %}
  {%- if symbols.size > 0 or conventions.size > 0 %}
  <h2 id="{{ section.id }}">{{ section.title }}</h2>

  {%- if symbols.size > 0 %}
  <div class="notation-list">
    {%- for e in symbols %}
      {%- if e.example %}{% assign shown = e.example %}{% else %}{% assign shown = e.macro | prepend: "\" %}{% endif %}
    <div class="notation-entry"{% if e.macro %} id="notation-{{ e.macro }}"{% endif %}>
      <span class="notation-symbol">${{ shown | escape }}$</span>
      <code class="notation-tex">{{ shown | escape }}</code>
      <span class="notation-meaning">{{ e.meaning | escape }}{% if e.link and e.link != "" %} <a href="{{ e.link | relative_url }}">Defined here →</a>{% endif %}</span>
    </div>
    {%- endfor %}
  </div>
  {%- endif %}

  {%- if conventions.size > 0 %}
  <ul class="notation-conventions">
    {%- for e in conventions %}
    <li id="notation-{{ section.id }}-convention-{{ forloop.index }}">{{ e.convention | escape }}{% if e.link and e.link != "" %} <a href="{{ e.link | relative_url }}">Defined here →</a>{% endif %}</li>
    {%- endfor %}
  </ul>
  {%- endif %}
  {%- endif %}
{%- endfor %}
</div>
