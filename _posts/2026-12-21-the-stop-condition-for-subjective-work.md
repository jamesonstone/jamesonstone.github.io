---
layout: post
title: "The Stop Condition for Subjective Work"
category: engineering
date: 2026-12-21 15:20:00 -0500
---

Telling a coding agent to "keep iterating until you reach a local maximum" sounds disciplined, but on subjective work—a ruleset, a prompt, a spec, a UI pass, a refactor—it breaks down in two predictable ways. Without an objective stopping rule, the agent either does one polite scan and declares convergence, or keeps inventing knobs, caveats, and edge cases to prove the next pass did work. Open-ended polish loops don't converge; they either stall or bloat.

The premise behind that failure is that subjective artifacts have no testable surface. Most of them do. When an agent reviews its own ruleset or draft, the real defects are rarely matters of taste. They are name collisions when two outputs share a page, unstated defaults that force the next reader to guess, contradictions between prose and examples, or fallbacks that break under a different renderer. What looks subjective from inside the author's context window becomes concrete the moment a fresh consumer tries to use it.

That reframing is what motivated adding `kp iterate` as a new built-in prompt [1]. Instead of asking an agent to "improve" an artifact in the abstract, the prompt anchors every pass on four controls: a real consumer test that simulates who or what uses the artifact next without prior chat context; a defect rubric that separates concrete failure and consumer divergence (High and Medium) from stylistic preference (Low); an anti-bloat guardrail requiring every addition to prevent an observed failure while favoring tightening or deletion over new complexity; and an explicit stop condition—zero High or Medium defects on a fresh pass, capped at three passes.

Where the loop lives matters as much as what it says. It belongs in `kp` as a manually invoked prompt rather than in Kit as a repository rule. Repository rules work when their triggers are crisp and their job is holding standing invariants. A multi-pass refinement loop has no clean automatic trigger: run it on every routine fix and you burn cycles on noise; make the trigger vague and agents skip it inconsistently. Standing rules define what good looks like; the operator decides when a high-leverage draft warrants a convergence loop.

The strongest objection is that a rubric and a pass cap only catch failure modes, not taste. A cold consumer test can prove a document is unambiguous without proving it is good. That is true, and it marks the real boundary of automation. Taste still belongs to a human rejecting what feels wrong—the same filter I described in [Saying No Is Easy](/blog/2026/12/17/saying-no-is-easy.html). The point of `kp iterate` is not to automate taste. It is to burn off the false subjectivity—ambiguity, drift, and speculative bloat—so that what reaches human judgment is already coherent, and the loop knows when to stop.

---

[1] [kp PR #85](https://github.com/jamesonstone/kp/pull/85), add `kp iterate` built-in prompt
