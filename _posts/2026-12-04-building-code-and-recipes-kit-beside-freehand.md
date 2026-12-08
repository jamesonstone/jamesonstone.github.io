---
layout: post
title: "Building Code and Recipes: Kit Beside Freehand"
category: engineering
date: 2026-12-04 15:05:00 -0500
---

Freehand removes recipes and keeps building code. Kit landed on almost the same split on its own, for different reasons.

A recipe says to fold in the eggs before the flour. A beginner needs that, and a good cook does better without it. Building code says you can't remove a load-bearing wall, and it stays right however skilled the builder is. Rules about how to work are recipes. Rules about what must never happen are building code.

Freehand is a harness, the program that runs an agent in a loop. Its one rule is "give the model a shell, its own memory, and a meter—and let it decide everything else." The host keeps the boundaries: "permissions, sandboxing, and total budgets limit what an agent may do, not how it should solve the task" [1].

Kit is a repository contract that sits on top of whatever harness you run, and it governs how work ships. It leaves planning to the agent: "Native agent planning owns research, clarification, design, and implementation planning. Kit supplies evidence and guardrails" [2]. Merge only under explicit human authorization. Slack is read-only by default. Only the human is author, committer, and assignee [2].

That is the same cut. Both also resist stopping for the human over trivia. Codex once halted and asked for a PDF when the data was still public [1]. Kit says "Never ask the user to choose between lanes" [2].

The differences come from the job each one is built for. Freehand runs in a sandbox and wants safety enforced there, "rather than by prompt-level rules" [1]. Kit governs a real repository, with real GitHub and cloud credentials, inside someone else's harness. It states the boundaries an agent has to read, and it puts a check in code wherever code can hold one: `kit check` enforces file limits, `kit aws verify` checks the identity before an AWS command, and changes land in a worktree rather than the primary checkout [2]. Same principle, a different place to stand.

Freehand would question two recipes Kit keeps: a fresh-context review before every pull request, and a spec before source edits when the rationale would otherwise be lost [2]. Both are fixed before the task begins. Kit keeps them because a shared repository has a reviewer and a history. They make the work attributable and reversible. Freehand's scores measure task success, cost, and speed. They do not measure a wrong merge, a leaked secret, or lost work. Kit also does not choose the model, so the contract has to hold for the models people actually run. On Terminal-Bench 4, lower-tier models did better in their first-party harnesses, by 5.1 to 6.7 points [1].

One objection is that the review before every pull request is itself a recipe. What that step protects is a second reader, someone who is not the author. In a repository other people merge, that is building code. Whether the review has to sit in a fixed place in the sequence is a separate question, and [Harness Research I](https://jamesonstone.io/blog/2026/11/22/coding-agent-harness-research-what-the-repo-knows.html) already names the test: what would the model still have to guess if the instruction disappeared?

---

[1] Zezi Zeng et al., ["Freehand: The Bitter Lesson Comes to Agent Harnesses"](https://arxiv.org/abs/2612.02442), arXiv:2612.02442<br>
[2] [Kit](https://github.com/jamesonstone/kit), `README.md`, `docs/CONSTITUTION.md`, `AGENTS.md`, and `docs/references/rules/`
