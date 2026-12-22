---
layout: default
title: Blog
permalink: /
home: true
---

<div class="home-clouds" aria-hidden="true"></div>
<div class="home-page">
  <section class="home-writing" aria-labelledby="latest-post">
    {% if site.posts.size == 0 %}
    <h1 id="latest-post">Latest posts</h1>
    {% endif %}
    <ol class="post-list post-list--home" role="list">
      {% if site.posts.size > 0 %}
      <li class="home-featured">
        {% include home-post.html post=site.posts.first featured=true %}
      </li>
      {% endif %}
    </ol>
  </section>

  <section class="home-gallery" aria-label="Art">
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
                '<a class="home-art-link" href="' + escapeAttr(url) + '" aria-label="' + escapeAttr(label) + '">' +
                  '<span class="home-art-frame">' +
                    '<img src="' + escapeAttr(artwork.src) + '" alt="' + escapeAttr(artwork.alt) + '" width="' + width + '" height="' + height + '">' +
                  '</span>' +
                  '<span class="home-art-caption">' + escapeText(artwork.title) + '</span>' +
                '</a>'
              );
            } else {
              var figure = document.querySelector(".home-art");
              var image = figure.querySelector("img");
              var link = figure.querySelector(".home-art-link");
              image.setAttribute("width", width);
              image.setAttribute("height", height);
              image.setAttribute("alt", artwork.alt);
              image.setAttribute("src", artwork.src);
              link.setAttribute("href", url);
              link.setAttribute("aria-label", label);
              link.querySelector(".home-art-caption").textContent = artwork.title;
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
        <a class="home-art-link" href="{{ '/paintings/' | relative_url }}" aria-label="Explore paintings: Continuity of Complexity">
          <span class="home-art-frame">
            <img src="{{ '/assets/images/paintings/continuity-home.jpg' | relative_url }}" alt="Blue, white, and charcoal brushstrokes in Continuity of Complexity" width="1100" height="825">
          </span>
          <span class="home-art-caption">Continuity of Complexity</span>
        </a>
      </noscript>
    </figure>
    <a class="home-art-index-link" href="{{ '/art/' | relative_url }}">All art <span aria-hidden="true">↗</span></a>
  </section>

  <section class="home-post-index" aria-labelledby="latest-posts">
    <div class="home-section-heading">
      <h2 id="latest-posts">Latest posts</h2>
      <a href="{{ '/blog/' | relative_url }}">All posts <span aria-hidden="true">↗</span></a>
    </div>
    {% if site.posts.size > 1 %}
    <ol class="post-list post-list--home home-more-posts" start="2" role="list">
      {% for post in site.posts offset: 1 limit: 4 %}
      <li>
        {% include home-post.html post=post %}
      </li>
      {% endfor %}
    </ol>
    {% endif %}
  </section>

  <aside class="home-projects" id="site-family" aria-labelledby="home-projects">
    <h2 id="home-projects">Projects</h2>
    <p><a href="{{ '/reasoning-machines/' | relative_url }}">[reasoning machines]</a></p>
    <p>Studios and projects in software, systems, and applied AI.</p>
    <a class="home-projects-link" href="{{ '/projects/' | relative_url }}">All projects</a>
    <p class="home-tagline" data-random-tagline>Just put the AGI in the bag, bro.</p>
  </aside>
</div>
