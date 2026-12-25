---
kit_metadata_version: 1
artifact: "spec"
workflow_version: 3
phase: "validate"
feature:
  id: "0010"
  slug: "product-pages"
  dir: "0010-product-pages"
---
# SPEC

## PURPOSE

Give Kit a dedicated product site and make it the easiest project to find. Bring HexPad and Kit into the visual language of the rest of the personal site.

## CONTEXT

The Projects redesign uses a shared colored masthead, wide navigation, white reading surface, and coral heading accents. The initial HexPad site uses the default reading surface with separate styling. Kit currently links straight to its source repository. The Kit v3 README and release assets provide the install instructions.

## REQUIREMENTS

- Serve Kit at `/kit/` and use the same Projects masthead and navigation pattern on `/kit/` and `/hexpad/`.
- Give Kit the full lead row of the featured Projects list and the first entry in the public project index.
- Provide Kit install, release, documentation, and source links. Keep HexPad’s canonical URL, install anchor, release link, and Scratchpad example.
- Include both pages in the full public text export with working links and readable examples.

## ACCEPTED PLAN

Reuse the Projects masthead and shared site shell. Move HexPad and Kit onto shared product-page styles, give Kit the lead card, and publish through the existing GitHub Pages pipeline. Extend the rendered route and machine-content checks, then inspect the pages on desktop and mobile.

## DECISIONS

Keep product copy in each page’s Markdown source so HTML and the text export use the same material. Use a real terminal example on Kit and the existing draft example on HexPad. Host Kit under the personal site so the Projects index and product page ship together.

## DISCOVERIES

Kit v3 publishes builds for macOS, Linux, and Windows. Its source install path is `github.com/jamesonstone/kit/v3/cmd/kit@latest`.

## VALIDATION

`bundle exec jekyll build`, `ruby scripts/validate_site.rb`, all Ruby and Node suites, and workflow lint passed. The safe-mode fixture verifies Kit’s lead position, product-page routes, navigation, and machine-readable links. Chromium checked Projects, Kit, and HexPad from 320 to 1920 pixels. It confirmed the same masthead palette, visible keyboard focus, working install anchors, and no horizontal overflow.

## OUTCOME

Kit has a product page with release links, install instructions, and a short command example. Both product pages use the Projects masthead, and the Projects index opens its featured list with Kit.

## REPOSITORY MEMORY

DESIGN.md records the shared product-page design and Kit’s placement. The HexPad feature spec links to this page for the common design.

## Kit design essay

GH-323 adds a reading section to the Kit page. Keep the overview and install instructions easy to reach. Explain the distinction between repository knowledge, contextual rules, and repeatable checks through one example and link to the published research. Use Markdown for the essay so both full-content exports carry the same prose.

The Jekyll build and site validator passed. The safe-mode fixture passed 335 assertions and verifies the essay heading and a research link in the export. Chromium checked the reading section from 320 to 1440 pixels with visible focus and no horizontal overflow. All three published research destinations returned HTTP 200.
