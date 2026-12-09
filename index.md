---
layout: default
title: Blog
permalink: /
home: true
---

<div class="home-page">
  <section class="home-writing" aria-labelledby="latest-posts">
    <div class="home-section-heading">
      <h1 id="latest-posts">Latest posts</h1>
      <a href="{{ '/blog/' | relative_url }}">All posts</a>
    </div>
    <ol class="post-list post-list--home" role="list">
      {% for post in site.posts limit: 5 %}
      <li{% if forloop.first %} class="home-featured"{% endif %}>
        <article>
          <div class="home-post-meta">
            <time datetime="{{ post.date | date_to_xmlschema }}">{{ post.date | date: "%B %-d, %Y" }}</time>
            {% include category-label.html category=post.category %}
          </div>
          <h2><a href="{{ post.url | relative_url }}">{{ post.title | escape_once }}</a></h2>
          {% assign excerpt_text = post.excerpt | strip_html | normalize_whitespace | strip %}
          {% if excerpt_text.size < 30 %}
            {% assign excerpt_text = post.content | strip_html | remove_first: "tl;dr:" | normalize_whitespace | strip %}
          {% endif %}
          {% if excerpt_text != "" %}
            <p>{{ excerpt_text | truncatewords: 30, "…" | escape_once }}</p>
          {% endif %}
        </article>
      </li>
      {% endfor %}
    </ol>
  </section>

  <aside class="home-other" aria-label="Art and projects">
    <p class="home-tagline" data-random-tagline>Just put the AGI in the bag, bro.</p>
    <section aria-labelledby="home-art">
      <h2 id="home-art"><a href="{{ '/art/' | relative_url }}">Art</a></h2>
      {% assign art_posts = site.posts | where_exp: 'post', 'post.art_images.size > 0' %}
      <figure class="home-art">
        <script>
          (function () {
            var storageKey = "jamesonstone.homePainting";
            var gallery = "{{ '/paintings/' | relative_url }}";
            var artworks = [
              {
                src: "{{ '/assets/images/paintings/continuity-home.jpg' | relative_url }}",
                title: "Continuity of Complexity",
                alt: "Blue, white, and charcoal brushstrokes in Continuity of Complexity"
              },
              {
                src: "{{ '/assets/images/paintings/amoteofdust-home.jpg' | relative_url }}",
                title: "A Mote of Dust Suspended in a Sunbeam",
                alt: "A Mote of Dust Suspended in a Sunbeam"
              },
              {
                src: "{{ '/assets/images/paintings/thelightthatbeckons-home.jpg' | relative_url }}",
                title: "The Light That Beckons",
                alt: "The Light That Beckons"
              },
              {%- for post in art_posts %}
                {%- for image in post.art_images %}
              {
                src: {{ image.src | relative_url | jsonify | replace: '<', '\u003c' }},
                title: {{ post.title | jsonify | replace: '<', '\u003c' }},
                alt: {{ image.alt | jsonify | replace: '<', '\u003c' }},
                width: {{ image.width | jsonify }},
                height: {{ image.height | jsonify }},
                url: {{ post.url | relative_url | jsonify | replace: '<', '\u003c' }}
              },
                {%- endfor %}
              {%- endfor %}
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

            function pickArtwork(lastSrc, shownSrc) {
              var lastPath = pathOf(lastSrc);
              var shownPath = pathOf(shownSrc);
              var choices = artworks.filter(function (artwork) {
                var path = pathOf(artwork.src);
                return path !== lastPath && path !== shownPath;
              });
              var pool = choices.length > 0 ? choices : artworks;
              return pool[Math.floor(Math.random() * pool.length)];
            }

            function escapeAttr(value) {
              return String(value).replace(/&/g, "&amp;").replace(/"/g, "&quot;").replace(/</g, "&lt;");
            }

            function escapeText(value) {
              return String(value).replace(/&/g, "&amp;").replace(/</g, "&lt;");
            }

            function applyArtwork(artwork, insert) {
              var width = artwork.width || 1100;
              var height = artwork.height || 825;
              var url = artwork.url || gallery;
              var label = (artwork.url ? "Read art post: " : "Explore paintings: ") + artwork.title;
              if (insert) {
                document.write(
                  '<img src="' + escapeAttr(artwork.src) + '" alt="' + escapeAttr(artwork.alt) + '" width="' + width + '" height="' + height + '">' +
                  '<figcaption><a href="' + escapeAttr(url) + '" aria-label="' + escapeAttr(label) + '">' +
                    escapeText(artwork.title) + '</a></figcaption>'
                );
              } else {
                var figure = document.querySelector(".home-art");
                var image = figure.querySelector("img");
                var link = figure.querySelector("figcaption a");
                image.setAttribute("width", width);
                image.setAttribute("height", height);
                image.setAttribute("alt", artwork.alt);
                image.setAttribute("src", artwork.src);
                link.setAttribute("href", url);
                link.setAttribute("aria-label", label);
                link.textContent = artwork.title;
              }
              writeLast(artwork.src);
            }

            applyArtwork(pickArtwork(readLast()), true);
            window.addEventListener("pageshow", function (event) {
              if (event.persisted) {
                var image = document.querySelector(".home-art img");
                applyArtwork(pickArtwork(readLast(), image && image.getAttribute("src")), false);
              }
            });
          }());
        </script>
        <noscript>
          <img src="{{ '/assets/images/paintings/continuity-home.jpg' | relative_url }}" alt="Blue, white, and charcoal brushstrokes in Continuity of Complexity" width="1100" height="825">
          <figcaption><a href="{{ '/paintings/' | relative_url }}" aria-label="Explore paintings: Continuity of Complexity">Continuity of Complexity</a></figcaption>
        </noscript>
      </figure>
    </section>
    <section id="site-family" aria-labelledby="home-projects">
      <h2 id="home-projects">Projects</h2>
      <p><a href="{{ '/reasoning-machines/' | relative_url }}">[reasoning machines]</a></p>
      <p>Studios and projects in software, systems, and applied AI.</p>
      <a class="home-projects-link" href="{{ '/projects/' | relative_url }}">All projects</a>
    </section>
  </aside>
</div>
