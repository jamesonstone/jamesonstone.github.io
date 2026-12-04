---
layout: default
title: Blog
permalink: /blog/
blog_index: true
---

<header class="blog-hero">
  <div class="blog-hero__text">
    <h1 id="blog">Blog<span aria-hidden="true">.</span></h1>
    <p>Short notes and migrated archive posts.</p>
  </div>
  <img class="blog-hero__art"
    src="{{ '/assets/images/blog/paper-boat.webp' | relative_url }}"
    width="1050" height="700" fetchpriority="high" alt="">
</header>

{% assign post_years = site.posts | group_by_exp: "post", "post.date | date: '%Y'" %}
{% for year in post_years %}
  <section class="blog-year" aria-labelledby="blog-year-{{ year.name }}">
    <h2 id="blog-year-{{ year.name }}">{{ year.name }}</h2>
    <ul class="blog-posts" role="list">
      {% for post in year.items %}
        <li>
          <a class="blog-post" href="{{ post.url | relative_url }}">
            <time datetime="{{ post.date | date_to_xmlschema }}">{{ post.date | date: "%B %-d, %Y" }}</time>
            <span class="blog-post__title">
              {{ post.title }}
              {% if post.archive %}<span class="note note--archive">Archive</span>{% endif %}
            </span>
            <span class="blog-post__pill">{% include category-pill.html category=post.category %}</span>
            <span class="blog-post__arrow" aria-hidden="true">→</span>
          </a>
        </li>
      {% endfor %}
    </ul>
  </section>
{% endfor %}
