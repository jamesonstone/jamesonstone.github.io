---
layout: default
title: Art
description: Paintings and prompt-generated art by Jameson Stone.
permalink: /art/
---

<h1>Art</h1>

<section aria-labelledby="art-paintings">
  <h2 id="art-paintings">Paintings</h2>
  <p><a href="{{ '/paintings/' | relative_url }}">View the paintings gallery</a></p>
  {% for painting in site.data.paintings %}
    <article>
      <h3><a href="{{ '/paintings/' | relative_url }}#{{ painting.id }}">{{ painting.title | escape }}</a></h3>
      {% include art-images.html images=painting.previews lazy=true %}
    </article>
  {% endfor %}
</section>

<section aria-labelledby="art-posts">
  <h2 id="art-posts">Art</h2>
  <p>AI-generated images with short reflections.</p>
  {% assign art_posts = site.posts | where_exp: 'post', 'post.art_images.size > 0' %}
  {% for post in art_posts %}
    <article>
      <h3><a href="{{ post.url | relative_url }}">{{ post.title | escape_once }}</a></h3>
      {% include art-images.html images=post.art_images lazy=true %}
    </article>
  {% endfor %}
</section>
