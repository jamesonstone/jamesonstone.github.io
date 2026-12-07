---
version: alpha
name: Jameson Stone
description: Warm white, dark ink, and vermilion for a writing-led personal site.
---

## Design

Use warm white for the reading surface, dark ink for type, and vermilion for links and emphasis. Use spacing, restrained type scale, and thin rules to structure the pages. The site's paintings and essay illustrations provide the visual detail.

## Colors

```yaml
colors:
  surface: "#FFF9F0"
  on-surface: "#2A201B"
  secondary: "#65544A"
  accent: "#A73024"
  accent-hover: "#792519"
  outline: "#E3D5C8"
  code-surface: "#F5ECE2"
```

Thin rules separate related groups. Use a vermilion outline for keyboard focus and an underline for the active navigation item. Keep links and focus visible in high-contrast modes and with reduced motion.

## Typography

Use Manrope for headings, navigation, and metadata. Use Source Serif 4 for long-form prose and retain the existing monospace stack for code. Keep article content within the 42.5rem reading measure. Home, archive, and shared navigation can use the wider 64rem shell.

## Page hierarchy

- Put the newest published post at the top of the homepage writing section. Make the following posts easy to scan. Give paintings and projects their own visible links.
- Lead the archive with one illustrated essay and then the complete list by year. Show dates and topics in plain text.
- Lead each article with its title, date, and topic. Keep the route to the archive visible and preserve the article body.
- Use the shared links and current-section cues on all pages. Keep the site name plain and use an image only where it identifies a work or helps introduce an essay.

[Blog redesign rationale](docs/specs/0006-blog-redesign/SPEC.md)
