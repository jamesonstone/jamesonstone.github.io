---
layout: post
title: "Coding-Agent Harness Research III: A Minimal Baseline for Design"
category: engineering
date: 2026-12-03 10:00:00 -0500
---

What should a harness put in `DESIGN.md` before a project has a brand? Kit's first `DESIGN.md` template listed visual principles in plain prose. Every agent read advice about hierarchy, whitespace, and contrast, and every agent still had to invent a palette, type scale, spacing grid, and component defaults from scratch. Prose without concrete values describes a region, not a starting point [1].

Kit PR #312 replaces that starter with a minimal, clean initial design in the `google-labs-code/design.md` format [2][3]. YAML front matter holds document metadata (`version`, `name`, `description`), and fenced `yaml` blocks sit inside canonical sections in spec order (`Overview` through `Do's and Don'ts`) so tokens stay beside the prose explaining why they exist. `kit init` scaffolds the file when missing and records managed ownership in `.kit.yaml`. `kit reconcile` creates missing files, upgrades unmodified prior Kit defaults (by installed hash or exact shipped digest, normalized across line endings), preserves local edits with an advisory, and replaces customized guidance only on explicit `--force --file DESIGN.md`.

The strongest objection to shipping concrete defaults is that a shared palette, type scale, spacing grid, and component set can quietly become an unintended house style across unrelated projects. Default values carry inertia: once agents read them, teams may ship Kit's neutral look instead of making deliberate product choices. The safeguard is treating the starter strictly as an editable cold-start scaffold rather than a locked contract. Because `kit reconcile` preserves any customized `DESIGN.md` and `kit check --project` validates file health without enforcing Kit's starter tokens, projects can replace every color, font, and radius the moment brand decisions exist while still starting from coherent, WCAG-checked contrast tokens on day one.

Two tradeoffs shaped the change. First, Kit does not embed or invoke `@google/design.md` at runtime. Keeping the CLI a self-contained Go binary means `kit check --project` validates presence, readability, non-empty content, and unmodified-default drift offline, while Go unit tests and `@google/design.md lint`/`export` validate the shipped template's structure and tokens during development. Second, the published `@google/design.md` linter recognizes five YAML token groups (`colors`, `typography`, `spacing`, `rounded`, `components`) and flags a top-level `motion:` block as `token-like-ignored`, even though upstream `docs/spec.md` documents it. Putting motion timings in crisp prose under `## Motion & Micro-interaction` keeps the canonical section order and clears the warning.

Validation surfaced two concrete catches. Growing `DESIGN.md` pushed one integration test's dry-run diff to 67,041 bytes, crossing the 64 KiB OS pipe buffer and exposing a latent deadlock in `captureStdout` that only drained the pipe after the test function returned. Draining the pipe concurrently resolved it under `go test -race ./...`. Separately, the cold pre-PR review caught that prose assigning `#E5E5E5` (`1.26:1` on `#FFFFFF`) as the default input border contradicted the file's own WCAG 2.2 AA `3:1` UI-boundary claim even though `@google/design.md lint` passed with zero warnings. Switching default input borders to `#525252` (`7.81:1`) fixed the contradiction.

`npx @google/design.md lint DESIGN.md` reported 0 errors and 0 warnings, and Tailwind v3, Tailwind v4, and DTCG exports succeeded. Local `gofmt`, `make vet`, `make lint`, `go test -race ./...`, `make build`, `kit check --project`, and scratch-directory `init`/`reconcile` smoke checks passed [2]. What remains untested is rendering a real web interface from these tokens in a browser and reconciling downstream repositories after release.

---

[1] [DESIGN.md philosophy](https://github.com/google-labs-code/design.md/blob/main/PHILOSOPHY.md), concrete references over adjectives<br>
[2] [Kit #312](https://github.com/jamesonstone/kit/pull/312), adopt `google-labs-code/design.md` for managed `DESIGN.md`<br>
[3] [google-labs-code/design.md](https://github.com/google-labs-code/design.md), format specification and linter
