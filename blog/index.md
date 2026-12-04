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
  <script>
    (function () {
      var storageKey = "jamesonstone.blogHero";
      var images = [
        "{{ '/assets/images/blog/paper-boat.webp' | relative_url }}",
        "{{ '/assets/images/blog/writing-is-thinking.webp' | relative_url }}",
        "{{ '/assets/images/blog/memory-lake.webp' | relative_url }}",
        "{{ '/assets/images/blog/bitter-lesson-one-level-down.webp' | relative_url }}",
        "{{ '/assets/images/blog/progressive-overload.webp' | relative_url }}",
        "{{ '/assets/images/blog/golden-retriever-energy.webp' | relative_url }}",
        "{{ '/assets/images/blog/kit-beside-freehand.webp' | relative_url }}",
        "{{ '/assets/images/blog/superposition.webp' | relative_url }}",
        "{{ '/assets/images/blog/adjacent-problems.webp' | relative_url }}",
        "{{ '/assets/images/blog/score-is-part-of-the-result.webp' | relative_url }}",
        "{{ '/assets/images/blog/stop-saying-thank-you.webp' | relative_url }}"
      ];

      function readLast() {
        try {
          return window.sessionStorage.getItem(storageKey);
        } catch (_error) {
          return null;
        }
      }

      function writeLast(value) {
        try {
          window.sessionStorage.setItem(storageKey, value);
        } catch (_error) {
          return;
        }
      }

      function pathOf(value) {
        if (!value) {
          return "";
        }
        try {
          return new URL(value, window.location.href).pathname;
        } catch (_error) {
          return value;
        }
      }

      function pickImage(blocked) {
        var blockedPaths = blocked.map(pathOf);
        var choices = images.filter(function (src) {
          return blockedPaths.indexOf(pathOf(src)) === -1;
        });
        var pool = choices.length > 0 ? choices : images;
        return pool[Math.floor(Math.random() * pool.length)];
      }

      function shownSrc() {
        var image = document.querySelector(".blog-hero__art");
        return image ? image.getAttribute("src") : null;
      }

      function escapeAttr(value) {
        return String(value).replace(/&/g, "&amp;").replace(/"/g, "&quot;").replace(/</g, "&lt;");
      }

      function showImage(src, insert) {
        if (insert) {
          document.write('<img class="blog-hero__art" src="' + escapeAttr(src) + '" width="1050" height="700" fetchpriority="high" alt="">');
        } else {
          var image = document.querySelector(".blog-hero__art");
          if (image) {
            image.setAttribute("src", src);
          }
        }
        writeLast(src);
      }

      showImage(pickImage([readLast()]), true);
      window.addEventListener("pageshow", function (event) {
        if (event.persisted) {
          showImage(pickImage([readLast(), shownSrc()]), false);
        }
      });
    }());
  </script>
  <noscript>
    <img class="blog-hero__art"
      src="{{ '/assets/images/blog/paper-boat.webp' | relative_url }}"
      width="1050" height="700" fetchpriority="high" alt="">
  </noscript>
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
