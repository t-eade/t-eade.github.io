---
title: "Glossary"
description: "Short definitions of the terms used across the site, with links to the full definitions."
permalink: /glossary/
---

Short definitions of the terms used across the site, with links to the full definitions.

<dl class="glossary">
{%- assign gloss_entries = site.data.glossary | sort_natural: "term" -%}
{%- for entry in gloss_entries %}
  <dt id="glossary-{{ entry.key }}">{{ entry.term }}</dt>
  <dd>{{ entry.short | escape }}{% if entry.link and entry.link != "" %} <a href="{{ entry.link | relative_url }}">Full definition →</a>{% endif %}</dd>
{%- endfor %}
</dl>
