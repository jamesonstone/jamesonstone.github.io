---
kind: ruleset
slug: art-post-workflow
description: Guides per-post artwork experiments, reference credits, and publication through the Art section.
status: active
applies_to:
  - art-posts
  - image-generation
  - editorial
read_policy_default: conditional
---

# Art post workflow

## Purpose

Give each new art post its own brief and use a repeatable path from selected images to a published post.

## Applies When

- Planning a new art study, generating or choosing illustrations for it, or preparing the resulting post for the site.

## Rules

### Develop the study

1. Start with the idea, feeling, or question the work should explore. Use a new brief for each post. Choose the subject, style, palette, number of candidates, and use of lettering for that brief.
2. If using a visual reference, identify the qualities to explore, such as line weight, silhouette, texture, or use of negative space. Develop distinct poses and compositions from those qualities.
3. Generate separate candidates so each image can stand on its own. Review them together and choose the pieces that serve the idea. Revisit a previous character or technique when it serves the new study.
4. Keep a short paragraph or a few sentences with the selected work. Use that space for the underlying idea or context.

Use this brief in the Art chat or wherever the images are generated:

> Explore [idea or feeling] through [subject or character]. Generate [number] separate illustrations using [style, palette, and lettering for this study]. Draw on [reference, if any] for [specific visual qualities]. Give each candidate a distinct pose, scene, or composition. Use [aspect ratio or other display constraints].

The [rubber-hose study](../../../_posts/2026-12-09-explorations-in-rubber-hose-animation.md) paired a ghost and a black cat. The study used American traditional tattoo linework, vintage cartoon shapes, and a muted palette of black, ivory, rust red, and olive. The ghost may return in a later study. The reference was Oceans Ate Alaska’s [Sad Ghost shirt artwork](https://www.oceansatealaska.co.uk/products/sad-ghost-black-acid-wash-t-shirt).

### Prepare the post

1. Hand off the selected image files, their intended order, the post title and copy, and any reference credits.
2. Save optimized WebP copies under `assets/images/art/`. Preserve the compositions and use matching aspect ratios where images are meant to appear side by side. Give every image descriptive alt text.
3. Use the existing Jekyll [Art post contract](../../specs/0007-art-posts/SPEC.md). List each image in `art_images` with `src`, `alt`, `width`, and `height`. The site uses this list for the post, the Art index, and individual entries in the homepage rotation. Check the Art index crop for wide or tall artwork. Set `preview_x` or `preview_y` in the image entry from 0 to 100 to keep a subject in frame when the default centered crop would hide it.
4. Put source credits after the reflection. Keep a simple credit brief and link to the creator’s official destination when appropriate.
5. Follow the [post publishing workflow](../../../README.md#new-post-workflow) for metadata and the public index. Generate the [social card](../../specs/0005-social-previews/SPEC.md) for a new post.

## Verification

- Build and validate the site. Preview the post at desktop and phone widths. Check the image order, short reflection, and any credit.
- Verify that each image can appear individually on the homepage and lead back to the post.
