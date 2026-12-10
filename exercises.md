---
title: "Exercises"
description: "Worked solutions to textbook exercises, newest first."
permalink: /exercises/
mathjax: false   # no maths on this page; delete this line if it gains some
---

Worked solutions to textbook exercises, newest first.

{% for post in site.tags.exercises %}
- [{{ post.title }}]({{ post.url | relative_url }}), *{{ post.date | date: site.date_format }}*
  {% endfor %}