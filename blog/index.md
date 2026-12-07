---
layout: default
title: Blog
permalink: /blog/
blog_index: true
featured_post: /blog/2026/11/30/writing-is-thinking.html
featured_image: /assets/images/blog/writing-is-thinking.webp
featured_summary: "A generated document skips the part where I find out what I actually believe."
---

<h1 class="blog-title" id="blog">Blog</h1>

{% assign featured = site.posts | where: "url", page.featured_post | first %}
{% if featured %}
<section class="blog-feature" aria-labelledby="blog-feature-title">
  <a class="blog-feature__link" href="{{ featured.url | relative_url }}" aria-labelledby="blog-feature-title">
    <div>
      <h2 id="blog-feature-title">{{ featured.title | escape_once }}</h2>
      <p>{{ page.featured_summary | escape }}</p>
    </div>
    <img src="{{ page.featured_image | relative_url }}" width="1050" height="700" alt="">
  </a>
</section>
{% endif %}

{% assign post_years = site.posts | group_by_exp: "post", "post.date | date: '%Y'" %}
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
