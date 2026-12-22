---
layout: post
title: "Visual Agent Memory III: Bit-Plane Layered Trajectory Surfaces"
category: ai
date: 2026-12-22 14:20:00 -0500
---

Project Iris course-corrected by splitting a single `512 x 512` lossless RGB PNG into two fused bit-plane layers [1]. Every pixel carries visible temporal geometry in its upper nibble and exact machine-readable data in its lower nibble.

The Surface Layer occupies the upper `4` bits per channel. It is pure non-human-UI temporal geometry: no prose cards, no labels, and no interface chrome. `X` encodes continuous time across one week. `Y` encodes a conceptual coordinate. Collision-free topic hues separate up to eight distinct topics, burst luminescence highlights dense intervals, salience scales each event node, and quadratic Bezier curves trace causal, supersession, and fold trajectories across days.

![512x512 layered trajectory surface encoding 500 weekly events across seven vertical daily strips, five color-coded topic bands, salience-scaled nodes, and curved causal trajectories, with packed bit-plane substrate visible along the top margin.](/assets/images/blog/2026-12-22-visual-agent-memory-week-trajectory-surface.png)

The Substrate Layer occupies the lower `4` bits per channel, giving `12 bits/px` (`1.5 B/px`) of addressable payload capacity. The canvas divides vertically into `7` self-decoding daily time-strips, aligning visual locality with byte locality so a crop around a single day decodes independently without reading the rest of the week. Each strip opens with a Reed-Solomon-protected header, followed by `zlib`-compressed records wrapped in `GF(256)` `RS(255, 239)` error correction capable of repairing `t=8` corrupted bytes per codeword. Immutable birth content stays sealed behind `content_crc32`, while non-destructive epigenetic state (`LIVE`, `SUPERSEDED`, `RETIRED`) updates separately. A `surface_crc32` binds the upper visual plane to the substrate so even a single-bit visual tamper fails verification. Unused rows remain zero-padded so PNG DEFLATE collapses sparse days cleanly.

Packing binary data into the lower `4` bits bounds pixel deviation to `<= 15/255`. Across benchmark scales, measured image similarity holds at `PSNR 31.5-39.2 dB` against raw renders (`36.4-51.3 dB` against quantized upper-plane renders), with `4x` downsample correlation at `0.982-0.991` [1]. Those metrics measure pixel similarity rather than live VLM accuracy; whether a vision encoder retains that trajectory geometry remains an untested inference until live model evaluations run.

A fair objection is architectural coupling. Why fuse visual gestalt and binary records into one PNG instead of storing a thumbnail beside a database? Fusing them eliminates pointer drift. One immutable file travels across caches, tool boundaries, and archives, verifies its own visual integrity through `surface_crc32`, and lets a single daily crop decode exact bytes without an external index.

---

[1] [Project Iris](https://github.com/inexoai/project-iris), PR #4 (merged at commit `84737f6`)

*Visual Agent Memory, part 3 of 4.* [Previous: The Human-UI Trap in Image Memory](/blog/2026/12/22/visual-agent-memory-the-human-ui-trap.html) · [Next: Measured Economics and Honest Limits](/blog/2026/12/22/visual-agent-memory-measured-economics-and-honest-limits.html)
