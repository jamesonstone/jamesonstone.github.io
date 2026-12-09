---
kit_metadata_version: 1
artifact: spec
workflow_version: 3
phase: review
feature:
  id: "0007"
  slug: art-posts
  dir: 0007-art-posts
---
# Art posts

## PURPOSE

Give paintings and prompt-generated artwork a shared entry point. Publish generated pieces with the author's short notes and show each image on its own in the homepage rotation.

## CONTEXT

[GH-197](https://github.com/jamesonstone/jamesonstone.github.io/issues/197) extends the [blog redesign](../0006-blog-redesign/SPEC.md) and its homepage painting rotation. The first post pairs two rubber-hose illustrations with a reflection on a contemplative character.

## REQUIREMENTS

- Use Art in the header. Give visitors direct access to Paintings and to the Art posts. Keep the existing paintings gallery and its URL.
- Publish one post titled “explorations in rubber-hose animation” with the author's text. Center the two images at equal size in a single row above the text, including on phones.
- List the post in Art, Blog, the homepage's latest posts, and the feed. Give each image its own entry in the homepage rotation, where all three existing paintings remain eligible.
- Keep the Jekyll publication workflow and keyboard and no-JavaScript browsing. Deliver through a pull request for review.

## ACCEPTED PLAN

1. Put the artwork list in post front matter and render it above the normal Markdown body. Discover Art posts by the presence of that list.
2. Add an Art page and extend the existing homepage rotation. Both images link to the same post, and the existing paintings remain individually eligible.
3. Update the public machine indexes and cover the routes, responsive layout, and rotation with the site validator and a browser preview.

## DECISIONS

An Art post is a regular published Jekyll post with an `art_images` list. Store each image's path, alt text, and intrinsic dimensions in the list. The list determines the order within the post. The animation study uses the existing AI topic.

## DISCOVERIES

The rotation already selects a single image before requesting it and picks again after browser-history restoration. Reuse that behavior, including the static painting fallback.

The original compositions have matching 1535×1024 dimensions. The web copies keep those dimensions and share one optimized WebP per illustration between the Art page, post, and homepage. They total about 410 KiB.

## VALIDATION

The GitHub Pages-compatible Jekyll build, site invariants, Ruby suites, JavaScript tests, and machine-content regression test pass. In Chromium, the Art index and Blog lead to the same post, the Paintings URL still serves all three works, and the new post appears in the homepage's latest list and RSS. The images render at equal size in one centered row above the supplied paragraph at 320, 390, and 1440 pixels.

A controlled browser run selected each of the five homepage rotation entries individually. The run verified no immediate repeat on reload, correct image and destination updates on the history-restoration event, and the static fallback with JavaScript disabled.

## OUTCOME

Visitors reach Paintings and generated-art posts through Art. The first post shows the ghost and cat illustrations as a pair. The homepage shows either illustration alone when it is selected and links to the post for its reflection.

## REPOSITORY MEMORY

This spec records the publishing contract for Art posts and how their images reach all three views. The [Art post workflow](../../references/rules/art-post-workflow.md) covers generation, selection, and source credits for future studies. The blog redesign spec links here for the follow-on navigation and rotation decisions.
