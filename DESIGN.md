---
version: alpha
name: Jameson Stone
description: Warm white, dark ink, and muted bronze for a writing-led personal site.
---

## Design

Use warm white for the reading surface and dark ink for type, including large linked headlines. Use muted bronze for smaller links, underlines, focus, and active navigation. Let spacing and thin rules establish hierarchy. The site's paintings and essay illustrations provide the color and texture.

The homepage opens with oversized black type on a violet-pink sky. The artwork aligns beside the lead excerpt and overlaps the transition into the solid white post index. On narrow screens, stack the lead essay, artwork, and post index. Keep the clouds within the top band and respect the system reduced-motion preference.

Blog, Art, Projects, Reasoning Machines, and About share the homepage's heavy type, wide header, white background, and coral accents. Their colored mastheads introduce the page's content. Keep the archive easy to scan, let artwork dominate its gallery, and make the featured project links visible on every screen. Use the Projects card style for the Reasoning Machines directory and give research tools their own section. Set About's footnotes beside the biography on wide screens and below it on phones.

Product pages use the Projects masthead, keep Projects active in the navigation, and pair the introduction and install links with a short example. Give Kit the first, full-width card in the featured Projects list.

## Colors

```yaml
colors:
  surface: "#FCFAF6"
  on-surface: "#2B2621"
  secondary: "#62574E"
  accent: "#745438"
  accent-hover: "#503920"
  outline: "#E3DBD0"
  code-surface: "#F1ECE4"
```

Thin rules separate related groups. Use a bronze outline for keyboard focus and an underline for the active navigation item. Keep links and focus visible in high-contrast modes and with reduced motion.

## Typography

Use Manrope for headings, navigation, and metadata. Use Source Serif 4 for long-form prose and retain the existing monospace stack for code. Keep article content within the 42.5rem reading measure. Home, archive, and shared navigation can use the wider 64rem shell.

## Page hierarchy

- Put the newest published post at the top of the homepage writing section. Make the following posts easy to scan. Give paintings and projects their own visible links.
- Lead the archive with one illustrated essay and then the complete list by year. Show dates and topics in plain text.
- Lead each article with its title, date, and topic. Keep the route to the archive visible and preserve the article body.
- Use the shared links and current-section cues on all pages. Place a decorative, rotating emoji before the site name. Use an image only where it identifies a work or helps introduce an essay.

[Blog redesign rationale](docs/specs/0006-blog-redesign/SPEC.md)
