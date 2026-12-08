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

  <aside class="home-other" aria-label="Paintings and projects">
    <p class="home-tagline" data-random-tagline>Just put the AGI in the bag, bro.</p>
    <section aria-labelledby="home-paintings">
      <h2 id="home-paintings">Paintings</h2>
      <figure class="home-art">
        <script>
          (function () {
            var storageKey = "jamesonstone.homePainting";
            var gallery = "{{ '/paintings/' | relative_url }}";
            var paintings = [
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
              }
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

            function pickPainting(lastSrc, shownSrc) {
              var lastPath = pathOf(lastSrc);
              var shownPath = pathOf(shownSrc);
              var choices = paintings.filter(function (painting) {
                var path = pathOf(painting.src);
                return path !== lastPath && path !== shownPath;
              });
              var pool = choices.length > 0 ? choices : paintings;
              return pool[Math.floor(Math.random() * pool.length)];
            }

            function escapeAttr(value) {
              return String(value).replace(/&/g, "&amp;").replace(/"/g, "&quot;").replace(/</g, "&lt;");
            }

            function escapeText(value) {
              return String(value).replace(/&/g, "&amp;").replace(/</g, "&lt;");
            }

            function applyPainting(painting, insert) {
              if (insert) {
                document.write(
                  '<img src="' + escapeAttr(painting.src) + '" alt="' + escapeAttr(painting.alt) + '" width="1100" height="825">' +
                  '<figcaption><a href="' + escapeAttr(gallery) + '" aria-label="Explore paintings: ' + escapeAttr(painting.title) + '">' +
                    escapeText(painting.title) + '</a></figcaption>'
                );
              } else {
                var figure = document.querySelector(".home-art");
                if (!figure) {
                  return;
                }
                var image = figure.querySelector("img");
                var link = figure.querySelector("figcaption a");
                if (image) {
                  image.setAttribute("src", painting.src);
                  image.setAttribute("alt", painting.alt);
                }
                if (link) {
                  link.textContent = painting.title;
                  link.setAttribute("aria-label", "Explore paintings: " + painting.title);
                }
              }
              writeLast(painting.src);
            }

            applyPainting(pickPainting(readLast()), true);
            window.addEventListener("pageshow", function (event) {
              if (event.persisted) {
                var image = document.querySelector(".home-art img");
                applyPainting(pickPainting(readLast(), image && image.getAttribute("src")), false);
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
