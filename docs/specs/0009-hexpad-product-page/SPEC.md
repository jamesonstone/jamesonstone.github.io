---
kit_metadata_version: 1
artifact: "spec"
workflow_version: 3
phase: "validate"
feature:
  id: "0009"
  slug: "hexpad-product-page"
  dir: "0009-hexpad-product-page"
---
# SPEC

## PURPOSE

Give HexPad a product page that explains what it does and takes readers to the released extension.

## CONTEXT

The personal site already runs on GitHub Pages and lists HexPad as a source repository. HexPad v0.8.0 releases an open-source VS Code extension as a VSIX. Reasoning Machines will list HexPad as a product and link to the same page.

## REQUIREMENTS

- Serve a branded, responsive page at `/hexpad/` with a download link, installation steps, and guidance on structured drafts, Scratchpad, and optional Copilot.
- Feature the product page on Projects and in the machine-readable public indexes.
- Describe the released VS Code extension. A standalone app and other unreleased features are outside the product page.

## ACCEPTED PLAN

Build the page in the existing Jekyll site and render it with the shared shell. Add a featured project entry and public index links. Validate the build and browser layout. The Reasoning Machines product link follows publication of the landing page.

## DECISIONS

Host the page on the existing GitHub Pages site so the two listings can use `https://jamesonstone.io/hexpad/` as the canonical URL. Link to the latest release rather than a versioned VSIX so the download does not go stale. Use Markdown source for the shared web page and full-content export so the install list and release links retain their semantics.

## DISCOVERIES

The latest public release has a VSIX. The existing engineering essay explains the original concept and reflects an earlier HexPad workflow. Current install and use instructions come from the extension repository.

## VALIDATION

`bundle exec jekyll build` and `ruby scripts/validate_site.rb` passed. The Ruby project updater, workflow, site validator, and safe-mode machine content tests passed. The Node site and metrics tests and workflow lint passed. Chromium showed the page from 320 through 1440 pixels with no horizontal overflow, visible keyboard focus, and no console errors. The Projects card, install anchor, canonical URL, release link, and machine-readable index links were checked in the rendered output.

## OUTCOME

The static page, Projects card, and public indexes are implemented in this repository. The standalone app remains outside the copy. The company listing is tracked at reasoningmachines/website#14 and can publish after the product page is live.

## REPOSITORY MEMORY

This spec retains the canonical URL, release boundary, and ordering for the company listing.

The [product-page spec](../0010-product-pages/SPEC.md) records the shared design for Kit and HexPad.
