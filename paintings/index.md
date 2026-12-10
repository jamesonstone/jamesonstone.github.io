---
layout: default
title: Paintings
permalink: /paintings/
---

# Paintings

A small visual archive.

<ul class="painting-list">
{% for painting in site.data.paintings %}
<li><img id="{{ painting.id }}" src="{{ painting.original | relative_url | escape }}" alt="{{ painting.title | escape }}">
  <h2>{{ painting.title | escape }}</h2>
  <p>{{ painting.description | escape }}</p>
</li>
{% endfor %}
</ul>
