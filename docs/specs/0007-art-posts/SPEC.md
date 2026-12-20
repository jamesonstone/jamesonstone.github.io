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
- Show each painting on the Art index with the same linked-title and image layout as Art posts. Link each title to its entry in the paintings gallery.
- Show Paintings and Art as separate horizontal strips with large, consistently filled preview frames. Show about two and a half artwork previews on wide screens. Enlarge previews on narrow screens and keep a portion of the next image visible. Each image in the Art strip uses the same preview size, and images from the same post share a centered linked title.
- Publish one post titled “explorations in rubber-hose animation” with the author's text. Center the two images at equal size in a single row above the text, including on phones.
- List the post in Art, Blog, the homepage's latest posts, and the feed. Give each image its own entry in the homepage rotation, where all three existing paintings remain eligible.
- Keep the Jekyll publication workflow and keyboard and no-JavaScript browsing. Deliver through a pull request for review.

## ACCEPTED PLAN

1. Put the artwork list in post front matter and render it above the normal Markdown body. Discover Art posts by the presence of that list.
2. Add an Art page and extend the existing homepage rotation. Both images link to the same post, and the existing paintings remain individually eligible.
3. Update the public machine indexes and cover the routes, responsive layout, and rotation with the site validator and a browser preview.
4. Add painting previews to the Art index using the shared image template and the existing smaller painting images. Render both painting views from the same entries.
5. Arrange the previews in horizontal strips so the painting previews leave room for Art on the first screen. Use native overflow for touch, trackpad, and keyboard navigation. Turn a vertical mouse-wheel gesture into sideways movement only while the hovered strip can scroll in that direction.
6. Give the Art index a wider layout and compact section headings so visitors can see larger images without horizontal page overflow. On narrow screens, let each preview occupy more of the strip while keeping the next image partly visible.
7. Size the Art strip by image count so a paired post has the same preview size per image as a single-image post. Keep each post grouped under one title.
8. Fill each carousel frame with a crop when the artwork ratio differs from its preview ratio. Center the crop by default and allow horizontal and vertical positions when the subject falls outside it. Keep the full composition available at the linked destination.

## DECISIONS

An Art post is a regular published Jekyll post with an `art_images` list. Store each image's path, alt text, and intrinsic dimensions in the list. The list determines the order within the post. The animation study uses the existing AI topic.

The Art index uses the smaller painting images already prepared for the homepage, while the dedicated gallery serves the originals with their descriptions. A shared painting list keeps the title, gallery anchor, preview, and original together.

The Art index uses the available window width up to a gallery-specific maximum. Preview sizing favors larger artwork when the window is too narrow for two and a half well-sized previews.

The Art strip assigns one column to each image and spans all of a post’s columns with its linked title. The Paintings strip uses 4:3 frames and the Art strip uses 3:2 frames. Crops fill these frames while preserving the image proportions. An Art image may set `preview_x` from 0 (left) to 100 (right) or `preview_y` from 0 (top) to 100 (bottom) when the default center crop would hide the subject. The earlier fit-inside layout left empty space around wide or tall images. Linked posts and the paintings gallery show the full compositions.

## DISCOVERIES

The rotation already selects a single image before requesting it and picks again after browser-history restoration. Reuse that behavior, including the static painting fallback.

The original compositions have matching 1535×1024 dimensions. The web copies keep those dimensions and share one optimized WebP per illustration between the Art page, post, and homepage. They total about 410 KiB.

## VALIDATION

The GitHub Pages-compatible Jekyll build, site invariants, Ruby suites, JavaScript tests, and machine-content regression test pass. In Chromium, the Art index and Blog lead to the same post, the Paintings URL still serves all three works, and the new post appears in the homepage's latest list and RSS. The images render at equal size in one centered row above the supplied paragraph at 320, 390, and 1440 pixels.

A controlled browser run selected each of the five homepage rotation entries individually. The run verified no immediate repeat on reload, correct image and destination updates on the history-restoration event, and the static fallback with JavaScript disabled.

The [painting preview follow-up](https://github.com/jamesonstone/jamesonstone.github.io/issues/207) adds a build regression for preview assets and gallery links. Chromium at 390 and 1440 pixels showed three uncropped painting previews and retained the side-by-side Art images. Following painting titles opened the corresponding gallery entries with the original images.

For the [scrolling follow-up](https://github.com/jamesonstone/jamesonstone.github.io/issues/209), Chromium showed two and a half cards in both sections at 390 × 844 and 1440 × 768, with the Art heading and the start of its image row visible. Wheel, arrow-key, and touch input moved the selected strip. Wheel input at both ends continued scrolling the page. The Jekyll build and Ruby and JavaScript regression tests passed.

The [gallery scale follow-up](https://github.com/jamesonstone/jamesonstone.github.io/issues/211) roughly doubled preview widths at 1440 and 390 pixels without adding horizontal page overflow or distorting the images. Chromium confirmed the wide-screen two-and-a-half-card layout, the next-card peek on phones, and wheel, keyboard, touch, and destination behavior. The Art image row began within the first viewport at 1440 × 768 and 390 × 844. At 320 × 568, the Art heading was visible and its images began below the fold.

For the [equal-size preview follow-up](https://github.com/jamesonstone/jamesonstone.github.io/issues/232), Chromium confirmed equal preview dimensions from 320 to 1724 pixels, one centered title per post, and independent strip scrolling. Painting previews and paired images within the post retained their prior layout. The Jekyll build test verifies that each rendered Art group declares its actual image count.

For the [filled preview follow-up](https://github.com/jamesonstone/jamesonstone.github.io/issues/236), Chromium pixel sampling confirmed that the wide orbital image fills the top and bottom of its frame. Portrait and panoramic fixtures filled both strips at phone and desktop widths. Keyboard scrolling and linked destinations retained their behavior, and the linked artwork retained its natural proportions.

The [Western Art studies](https://github.com/jamesonstone/jamesonstone.github.io/issues/264) exercise a right-aligned crop for the Texas watercolor. The Jekyll regression checks that the crop position reaches the Art preview only. Chromium confirms that the preview fills the same frame as adjacent images and the post renders the full panorama.

The [endless summer poster](https://github.com/jamesonstone/jamesonstone.github.io/issues/268) uses a vertical crop to show the truck in its Art preview. The Jekyll and Chromium checks cover both crop axes and confirm that the linked portrait keeps its full composition.

## OUTCOME

Visitors reach Paintings and generated-art posts through Art. The first post shows the ghost and cat illustrations as a pair. The homepage shows either illustration alone when it is selected and links to the post for its reflection.

The Paintings section previews each of the three paintings and links its title to the matching gallery entry.

Visitors browse large painting and illustration previews in independent side-scrolling strips. The partially visible next card cues scrolling at the starting position.

## REPOSITORY MEMORY

This spec records the publishing contract for Art posts and how their images reach all three views. The [Art post workflow](../../references/rules/art-post-workflow.md) covers generation, selection, and source credits for future studies. The blog redesign spec links here for the follow-on navigation and rotation decisions.
