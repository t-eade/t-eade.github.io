---
layout: single
title: Blog
description: "Chronological journal entries documenting my progress through algebra, geometry and topology."
permalink: /blog/
mathjax: false   # no maths on this page; delete this line if it gains some
---

## Mathematical Journal

This page contains chronological entries documenting my progress through algebra, geometry, and topology.

{% for post in site.posts %}
- [{{ post.title }}]({{ post.url | relative_url }})  
  *{{ post.date | date: site.date_format }}*
{% endfor %}
