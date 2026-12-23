---
layout: default
title: Blog
permalink: /blog/
blog_index: true
featured_post: /blog/2026/11/30/writing-is-thinking.html
featured_images:
  - /assets/images/blog/writing-is-thinking-paper-thoughts.webp
  - /assets/images/blog/writing-is-thinking-pencil-orbit.webp
  - /assets/images/blog/writing-is-thinking-ink-lantern.webp
featured_summary: "A generated document skips the part where I find out what I actually believe."
---

{% assign featured = site.posts | where: "url", page.featured_post | first %}
<div class="section-masthead blog-masthead">
  <h1 id="blog">Blog</h1>
  {% if featured %}
    <section class="blog-feature" aria-labelledby="blog-feature-title">
      <a class="blog-feature__link" href="{{ featured.url | relative_url }}" aria-labelledby="blog-feature-title" aria-describedby="blog-feature-summary">
        <div class="blog-feature__copy">
          <p class="blog-feature__label">Featured essay</p>
          <h2 id="blog-feature-title">{{ featured.title | escape_once }}</h2>
          <p id="blog-feature-summary">{{ page.featured_summary | escape }}</p>
        </div>
        <span class="blog-feature__art">
          {% capture feature_image %}<img src="{{ page.featured_images | first | relative_url }}" width="1050" height="700" alt="">{% endcapture %}
          <template data-blog-feature-images="{% for image in page.featured_images %}{{ image | relative_url | escape }}{% unless forloop.last %},{% endunless %}{% endfor %}">{{ feature_image }}</template>
          <noscript>{{ feature_image }}</noscript>
        </span>
      </a>
    </section>
  {% endif %}
</div>

{% assign post_years = site.posts | group_by_exp: "post", "post.date | date: '%Y'" %}
<nav class="blog-year-nav" aria-label="Archive years">
  <span>Archive</span>
  <ul role="list">
    {% for year in post_years %}
      <li><a href="#blog-year-{{ year.name }}">{{ year.name }}</a></li>
    {% endfor %}
  </ul>
</nav>
{% for year in post_years %}
  <section class="blog-year" aria-labelledby="blog-year-{{ year.name }}">
    <h2 id="blog-year-{{ year.name }}">{{ year.name }}</h2>
    <ul class="blog-posts" role="list">
      {% for post in year.items %}
        <li>
          <a class="blog-post" href="{{ post.url | relative_url }}">
            <span class="blog-post__title">{{ post.title | escape_once }}</span>
            <div class="blog-post__details">
              <time datetime="{{ post.date | date_to_xmlschema }}">{{ post.date | date: "%B %-d, %Y" }}</time>
              <span class="blog-post__topic">
                {% include category-label.html category=post.category %}
                {% if post.archive %}<span aria-hidden="true">·</span> Archive{% endif %}
              </span>
            </div>
          </a>
        </li>
      {% endfor %}
    </ul>
  </section>
{% endfor %}
