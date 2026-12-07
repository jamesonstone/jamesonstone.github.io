---
layout: post
title: "Memory Systems XXXI: Hooks Do Not Share a Lifecycle"
category: ai
date: 2026-12-06 10:30:00 -0500
---

A hook takes the decision to ask for memory away from the model. It only does that on a setup that has one, and the setups that do don't share a lifecycle.

[Hooks Without Capture](/blog/2026/12/06/memory-systems-hooks-without-capture.html) was about what a hook must not do. This part is about the other end of the spectrum. Not every setup has hooks, and the ones that do don't line up. Hooking the trailer to them means either committing to a specific model family or accepting that Nightingale is at the mercy of the model's non-determinism, including its own call about whether to ask for memory at all.

The vendors show how little lines up. Claude Code fires hooks per session, per turn, and per tool call, and its prompt hook can add context alongside the prompt [1]. Cursor's prompt hook can only allow or block a submission. Context goes in at session start or after a tool result [2]. The OpenAI Agents SDK has Python callbacks instead, such as `on_llm_start`, called just before each model call [3]. Is "before the step" a session, a turn, or a model call? It depends on the host.

The unit is the harness, not the model. Z.ai and MiniMax both document running their models inside Claude Code through an Anthropic-compatible endpoint [4][5]. Picking a model family does not tell you which hooks you get.

Where no usable hook exists, the only way to Serve is a tool the model chooses to call: the CLI, or the thin MCP front door. An early sketch of the wiring worked that way, one tool plus one line of instruction, with a hook as the optional piece for when you don't trust the model to remember to ask. [Search Is Not Serve](/blog/2026/12/02/memory-systems-search-is-not-serve.html) already says what that amounts to: search does nothing until the agent decides to look.

The specs do not pretend otherwise. Hooks are the primary path, the CLI is labeled degraded, and Serve fails open when the sidecar is missing. The contract is the same on every host, so each one needs only a thin adapter. Those adapters are stubs today, and the testing notes say integration against live Claude Code and Cursor hooks has not been checked.

The obvious objection is that a Serve the model has to ask for is not Serve at all. It is retrieval with extra steps. I agree it is weaker. I would rather name that than hide it behind one hook design and call it universal.

What the specs do not say yet is what counts as a step across hosts, and how to tell a Serve that was never asked for from one that came back empty.

---

[1] Anthropic, ["Hooks reference"](https://docs.claude.com/en/docs/claude-code/hooks), Claude Code documentation<br>
[2] Cursor, ["Hooks"](https://cursor.com/docs/agent/hooks), Cursor documentation<br>
[3] OpenAI, ["Lifecycle"](https://openai.github.io/openai-agents-python/ref/lifecycle/), OpenAI Agents SDK (Python) reference<br>
[4] Z.ai, ["Claude Code"](https://docs.z.ai/devpack/tool/claude), GLM Coding Plan documentation<br>
[5] MiniMax, ["Claude Code"](https://platform.minimax.io/docs/m-plan/claude-code), MiniMax platform documentation

*[A philosophical exploration in memory systems](/blog/2026/11/08/memory-systems-introduction.html), part 31.* [Terms](/blog/2026/11/08/memory-systems-terms.html) · [Previous: Hooks Without Capture](/blog/2026/12/06/memory-systems-hooks-without-capture.html) · [Next: Don't Undervalue the Classifier](/blog/2026/12/06/memory-systems-dont-undervalue-the-classifier.html)
