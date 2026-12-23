---
kit_metadata_version: 1
artifact: "spec"
workflow_version: 3
phase: "review"
feature:
  id: "0006"
  slug: "blog-redesign"
  dir: "0006-blog-redesign"
---
# Blog redesign

## PURPOSE

Make the newest writing immediately available while giving paintings and projects a visible place on the personal site. Make the full archive easy to scan and keep articles comfortable to read.

## CONTEXT

Tracking issue [GH-188](https://github.com/jamesonstone/jamesonstone.github.io/issues/188). The [design feedback](https://gist.github.com/birep/bb865b2799d3f86d55fde62d7911afbb) favors clear hierarchy and purposeful artwork, labels, and motion. The [previous homepage design](../0004-homepage-design/SPEC.md) introduced the five latest posts, rotating paintings, and a rotating blog illustration. The current site publishes from Jekyll through GitHub Pages.

## REQUIREMENTS

- The newest eligible post leads the homepage on every successful publish. The next newest posts follow by full publication timestamp. Same-day publication requires no homepage edit.
- Keep paintings and projects visible on the homepage. The archive opens with a compact illustrated feature linking to a specific essay, then shows every published post in reverse chronology grouped by year with dates and plain topic labels.
- Use warm white, dark ink, and muted bronze with clear sans-serif headings. Articles retain a comfortable reading measure, metadata, and a way back to the archive. Shared navigation preserves destinations and shows the current section.
- Keep existing post routes, article bodies and anchors, canonical links, social metadata, RSS, and link previews. Reading and browsing work with JavaScript disabled.

## ACCEPTED PLAN

1. Reuse Jekyll's published post collection for the homepage. Set its writing section ahead of secondary work in reading order.
2. Introduce the new palette and shared navigation, then apply the same hierarchy to the illustrated archive feature, chronology, and article header.
3. Update the site validator for the new presentation. Check a newer same-day post in an independent build, mobile and desktop rendering, keyboard navigation, and static links.
4. Deliver the implementation in a ready pull request. Observe GitHub Pages and verify the live site after the authorized merge.

## DECISIONS

- The preview showed that vermilion overwhelmed large titles. The final palette uses ink for headlines and limits muted bronze to smaller links and interaction cues.
- The homepage is generated from the newest published posts. The archive has its own illustrated essay feature so an image points to a specific article.
- Topics and archive provenance stay visible as text. The redesign initially used a plain site name in the shared header.
- [GH-195](https://github.com/jamesonstone/jamesonstone.github.io/issues/195) restores the decorative emoji that appeared before the site name. It changes on page entry and browser-history restoration, as it did before the redesign.

- [Art posts](../0007-art-posts/SPEC.md) extends the homepage rotation and replaces the Paintings navigation link with a shared Art entry point.
- [The Print Shop](https://github.com/jamesonstone/jamesonstone.github.io/issues/287) puts the rotating artwork on a mounted print beside the lead essay. Use the existing artwork so returning readers see different work from the collection. Put the print immediately after the lead essay on smaller screens so art gets a visible place before the rest of the reading list. Keep five posts in publication order and keep the newest title visually dominant.
- Use a full-print link so the image and caption open the same work. Lift and straighten the print on pointer hover and keyboard focus. Keep the mounted presentation and visible focus indication when the reader prefers reduced motion.
- [Future Index](https://github.com/jamesonstone/jamesonstone.github.io/issues/289) replaces the mounted print with an angular art frame and moves the other recent posts into a full-width index with a dedicated date and topic column. Keep the newest essay as the largest type, lead with it on every screen, and keep the art directly after it in reading order.
- [GH-293](https://github.com/jamesonstone/jamesonstone.github.io/issues/293) follows the selected full-width headline and violet-pink cloud mockup. On desktop the artwork starts beside the lead excerpt and overlaps the boundary with the white post index. On phones it follows the excerpt in normal flow.
- Pair each cloud image with its own hero colors. Select one local image per page entry and use tab storage to avoid immediate repeats. Confine the clouds and cursor response to the masthead and lead story area. The post index, projects, and footer use a solid white reading surface. Keep the background static on touch and with reduced motion.
- [GH-297](https://github.com/jamesonstone/jamesonstone.github.io/issues/297) carries the homepage's oversized type and violet, pink, and coral accents into the public Blog, Art, and Projects indexes. Use a shared masthead and white content surface, with a page-specific composition. Enlarge the illustrated archive feature and keep all year groups. Keep the paintings and illustrations in separate browsable strips. Give featured projects more visual weight while preserving the machine-readable source lists and the updater's Markdown boundaries.
- The user chose Life in Footnotes for About. Write a short first-person bio backed by published work. Use the existing ghost illustration, put linked notes beside the essay on wide screens, and keep those notes in reading order on phones. Use native footnote links and preserve the profile and contact destinations.
- The Blog archive rotates three illustrations for “Writing Is Thinking” when readers enter, reload, or return through browser history. Keep the art still during a visit, favor a different image from the last view in that tab, and use the first illustration when JavaScript is disabled. Insert the selected image from an inert template so a slow script does not trigger a request for the fallback too. The original article and its image stay at their existing URLs.

## DISCOVERIES

Recent posts already carry publication times with time-zone offsets. Jekyll exposes those times in its sorted post collection. The validator uses the RSS build time to check the eligible posts, so crossing a scheduled publication time after the build cannot invalidate an otherwise correct snapshot.

## VALIDATION

The site validator checks homepage order and timestamps, the linked archive illustration, complete yearly archive rows, and article metadata. An isolated build with two posts on the same date placed the later post first and excluded drafts and unpublished posts. A baseline comparison found 88 matching article bodies, routes, social and canonical tags, and archive entries, plus 20 matching RSS entries. Browser checks cover desktop and mobile navigation, focus, reduced motion, and static browsing.

The header emoji has a JavaScript regression test for page entry, browser-history restoration, and unavailable session storage. Browser checks cover the shared header and static fallback.

For The Print Shop, the normal Jekyll build and site validator confirm that all five posts remain in publication order across the two groups. Chromium confirmed the desktop hierarchy, the lead–art–recent posts order on phones, stable pointer hover, visible keyboard focus and activation, reduced motion, art rotation on reload and history restoration, and the linked no-JavaScript fallback.

For Future Index, the Jekyll build and validator confirmed the five-post feed and preserved artwork fallback. Chromium verified that reloads and history restoration change the sky, each new page requests one cloud image, pointer movement shifts the clouds across content sections, and the scene stays still with reduced motion and touch. Layout checks covered widths from 320 to 1440 pixels. The three local WebP backgrounds are ImageGen studies of blue cirrus, sea-glass wisps, and lilac altocumulus, with optimized files under `assets/images/home/`.

For GH-293, the original cirrus and lilac scenes take on the mockup's violet-pink palette. The ImageGen sunset scene uses the supplied reference's periwinkle-to-orchid sky and wispy coral clouds. It replaces the mint scene. The artwork uses the published gallery rotation, with edge-to-edge previews for landscape images near the frame proportions and full previews for portrait and very wide art.

The site validator checks the lead story and recent posts in rendered document order. Chromium verified the original mockup width, art overlap on desktop, the stacked phone layout, and a white post index from 320 to 1440 pixels. Rotation and the static art and sky fallbacks work, and cursor movement stops moving the clouds when it reaches the white area or reduced motion is enabled.

For GH-297, the Jekyll build, site validator, and project tests passed. Chromium verified the four pages from 320 to 1440 pixels, the Art gallery at 1920 pixels, blog year links, native gallery scrolling with keyboard, mouse, touch, and JavaScript disabled, and About footnote navigation and return links. The machine-content test verifies that the styled About illustration retains its own link to the published art post in both exports and that the Projects masthead preserves its existing fragment URL.

## OUTCOME

The homepage leads with the latest published post and keeps paintings and projects in a secondary column. The archive features “Writing Is Thinking” with a 3:2 illustration from a set of three. The remaining article list is chronological. The new color and typography apply across the existing templates and shared navigation.

## REPOSITORY MEMORY

This specification captures the redesign rationale. The Constitution owns ongoing publication and category presentation requirements, and DESIGN.md owns the site palette and type guidance.
