---
layout: post
title: "HexPad and the Work Before the Prompt"
category: engineering
date: 2026-12-08 10:50:00 -0500
---

“Fix the retry loop” sounds like a task. Read it again with the code open. Which failures should retry? How many attempts are acceptable? What test would show the loop can still stop? Each unanswered question is a decision the agent will make on your behalf.

I made HexPad to give those decisions a place to happen. It's an open-source VS Code extension for drafting coding-agent prompts in Markdown. Pick a scaffold from the Command Palette or the Explorer, then write the prompt in a regular editor alongside the code. The templates give you places to state the purpose, scope, constraints, validation, and what you want back. An advisory lint command points out missing sections while the draft is still easy to change.

Say the actual bug is that a request retries indefinitely after a timeout. The purpose can name the failure. The scope can point to the retry function. A constraint can keep the public API stable. Validation can ask for a regression test that counts the attempts and proves the function returns an error when the limit is reached. Once you write that last line, “fix the retry loop” has become a task someone else can review.

If you use GitHub Copilot inline suggestions for Markdown, the scaffold and the text you write under it give Copilot context as you type. I want the speed of an inline suggestion right where I'm making the decision. The exact number of retries still needs a reason, and the reason needs to survive reading the code. HexPad itself runs locally, with no model setup or API key.

You could do most of this with a file of templates. I wanted the few questions that make a prompt testable to be one command away, in the same editor where I can check the answers. A long prompt can still leave the important decision implicit. Start with the sentence that tells you how you'll know the work succeeded.

The [HexPad README](https://github.com/jamesonstone/hexpad#readme) has the setup steps, commands, and ways to contribute as the extension develops.
