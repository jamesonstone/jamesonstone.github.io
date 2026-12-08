---
layout: post
title: "HexPad and the Work Before the Prompt"
category: engineering
date: 2026-12-08 10:50:00 -0500
---

A coding agent can plan, edit, and test a change once it has a task. Writing the task still means deciding what to change and how to know it worked. Inline suggestions can help at that earlier point, one sentence at a time.

The idea behind HexPad is leveraging inline intelligence at the speed of thought. By per-line intelligence, I mean a suggestion at the sentence I'm working on. My thoughts can branch before I know what I want to say. A completion can surface a possibility I hadn't considered, and I can follow it, revise it, or keep typing. Staying in the draft makes it easier to pare those branches down to one sentence I can stand behind.

Take “fix the retry loop.” A timeout might mean the request never reached the server. It might also mean the server finished the write and the response got lost. An inline suggestion can bring that second case to mind while I'm writing the first. With the code open, I can turn the thought into a constraint the agent can act on. “Retry a timed-out write only if the server deduplicates the operation and the retry reuses the original idempotency key.” A regression test can simulate a lost response and verify that retrying with the same key applies the write once. A second test can verify that a write without a key gets one attempt.

That sentence makes my thinking clearer before it makes the prompt better. A precise constraint gives the agent a narrower search, a more useful test, and fewer reasons to stop and ask what I meant. A handful of sentences like that can make a prompt more accurate and effective, and save an entire round of rework.

A fluent suggestion can make the first plausible answer feel settled. If Copilot suggests retrying every timeout, I check whether the operation can safely run twice. If the code leaves the policy open, I ask before turning a guess into a constraint.

HexPad brings that way of drafting into VS Code. The open-source extension starts a Markdown draft with space for purpose, scope, constraints, validation, and expected output. GitHub Copilot can suggest the next line if you enable inline suggestions for Markdown. I can make the decision with the code beside me, then run HexPad's advisory lint to see what's still missing or unfinished. The scaffolds and lint run locally.

The [HexPad README](https://github.com/jamesonstone/hexpad#readme) has the setup steps, commands, and ways to contribute as the extension develops.
