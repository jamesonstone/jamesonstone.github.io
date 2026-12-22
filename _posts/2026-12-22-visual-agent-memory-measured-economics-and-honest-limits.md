---
layout: post
title: "Visual Agent Memory IV: Measured Economics and Honest Limits"
category: ai
date: 2026-12-22 14:30:00 -0500
---

Architecture claims mean nothing until measured against boring baselines. Project Iris benchmarked its `512 x 512` layered trajectory surface on synthetic weekly datasets from `16` to `2,000` events against SQLite, compact TSV, and TF-IDF cosine baselines, with `16/16` unit and verification tests passing [1].

On disk, the layered PNG beats SQLite at every tested scale, staying `1.87x` to `4.31x` smaller: `11.7 KB` vs `28.7 KB` at `16` events, `28.5 KB` vs `53.2 KB` at `100`, `55.0 KB` vs `167.9 KB` at `500`, and `132.1 KB` vs `569.3 KB` at `2,000` [1]. Zero-padded unused rows let PNG DEFLATE compress sparse weeks without wasting bytes on fixed-page database overhead. At `2,000` events, raw payload density reaches `2,105,698 B/MP`, `1,431x` denser than the Kanban prototype. In a maximum-capacity probe, one `512 x 512` PNG packed `10,937` synthetic events (`3.02 MB` raw JSON, `98,433` payload words) [1].

Retrieval splits into two stages, matching the pointer-then-slice pattern in [Reference and Resource](/blog/2026/12/22/memory-systems-reference-and-resource.html). First, a vision model inspects the whole week at a flat estimated token budget: `255` GPT-4o high tokens, `350` Claude tokens, or `258` Gemini tokens. Against TSV (`4 chars/token` estimate), the estimated GPT-4o high budget uses `2.25x` to `295.6x` fewer tokens across `16` to `2,000` events. Second, when a region matters, a deterministic crop decoder extracts the exact strip in `11.5-33.5 ms`, achieving `100%` temporal recall and `98-100%` trajectory recall from `100` to `2,000` events [1].

Now for the honest limits. Image memory does not replace a database. SQLite is still `~41x` faster on range queries (`0.015-0.823 ms`) and wins decisively on cross-year relational OLTP queries, joins, and mutable indexes. Second, `255` vision tokens buy whole-week trajectory gestalt, not optical OCR of `2,000` event payloads; the model sees structure and bursts, then relies on the crop decoder for exact text. Third, lossless transport is mandatory. Any proxy, CDN, or chat pipeline that re-encodes the PNG as JPEG destroys the lower bit-plane substrate.

Those constraints define where the approach belongs: bounded, lossless visual snapshots that give agents cheap temporal gestalt and fast local resolution. The next frontier is clear: embedding-driven `Y` axes that place related concepts naturally, multi-week mipmap pyramids for longer horizons, and live VLM gestalt-to-crop QA evaluations.

---

[1] [Project Iris](https://github.com/inexoai/project-iris), PR #4 (merged at commit `84737f6`)

*Visual Agent Memory, part 4 of 4.* [Previous: Bit-Plane Layered Trajectory Surfaces](/blog/2026/12/22/visual-agent-memory-bit-plane-layered-trajectory-surfaces.html) · [Start: Why Agent Context Has Shape](/blog/2026/12/22/visual-agent-memory-why-agent-context-has-shape.html)
