---
title: "Exercises"
description: "Worked solutions to textbook exercises, newest first."
permalink: /exercises/
---

Worked solutions to textbook exercises, newest first.

{% for post in site.tags.exercises %}
- [{{ post.title }}]({{ post.url | relative_url }}), *{{ post.date | date: "%d %B %Y" }}*
  {% endfor %}