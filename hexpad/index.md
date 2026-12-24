---
layout: default
title: HexPad
description: Draft and refine prompts for coding agents in VS Code. Start with a Markdown template or a freeform Scratchpad.
permalink: /hexpad/
hexpad_product: true
---

<div class="hexpad-landing" markdown="block">
<header class="hexpad-hero" markdown="block">
<div markdown="block">
<p class="hexpad-kicker">Open-source extension for VS Code</p>

# HexPad

<p class="hexpad-lead">A place to think before you prompt.</p>

Turn rough notes into a clear request for your coding agent. Draft in Markdown alongside the code you’re working on.

<div class="hexpad-actions" markdown="block">
[Download the VSIX](https://github.com/jamesonstone/hexpad/releases/latest)
[View source on GitHub](https://github.com/jamesonstone/hexpad)
</div>
</div>

<figure class="hexpad-sample" markdown="block">
<figcaption>Example Scratchpad</figcaption>

~~~
Could the archive work offline?

- Start with recent entries.
- Keep the last successful sync visible.

What should happen when the connection comes back?
~~~

</figure>
</header>

<section class="hexpad-section" aria-labelledby="start-where-you-are" markdown="block">

## Start where you are

<div class="hexpad-options" markdown="block">
<div markdown="block">

### Structured drafts

Choose Feature, Bug Fix, Update, Refactor, Docs, Tests, or Performance. Each type gives you a few relevant headings and a place for context.

</div>
<div markdown="block">

### Scratchpad

Paste fragments, questions, or half-formed ideas into a blank draft. Folded guidance invites the agent to brainstorm and build on what’s there.

</div>
</div>

Drafts are local Markdown files when you save them. Optional GitHub Copilot can suggest text as you type. Where supported, HexPad opens VS Code Chat beside your draft and adds it as context.

</section>

<section class="hexpad-section" id="install" aria-labelledby="install-in-vs-code" markdown="block">

## Install in VS Code

Requires VS Code 1.90 or later.

1. Download the `.vsix` from the [latest GitHub release](https://github.com/jamesonstone/hexpad/releases/latest).
2. In the Command Palette, run **Extensions: Install from VSIX…** and select the file.
3. Run **HexPad: New** and choose a draft type. Use **HexPad: Show Instructions** to see its folded guidance.

For inline suggestions, sign in to GitHub Copilot and enable suggestions for Markdown.

</section>
</div>
