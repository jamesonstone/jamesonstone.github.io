---
layout: post
title: "Memory Systems XXII: Sidecar and Harness"
category: ai
date: 2026-12-01 09:45:00 -0500
---

This is the first in a short, exploratory run of posts on sidecar architecture. It is a first pass at the idea, not a finished design.

The difference between a harness and a sidecar is who is in control.

A harness wraps the model and runs the loop. It builds the prompt, calls the model, runs the tools, and decides when to stop. A sidecar runs next to a loop that something else owns. It watches and supplies context, but it never runs the agent.

That difference shapes how each one grows. In a harness, every new capability goes into the wrapper as a tool, a rule, or a step. Over time the wrapper becomes the product, and because it is in charge of everything, it keeps growing. In a sidecar, the system is a separate process with a narrow contract with the main loop: here is an event, give me context; here is what happened, record it. Remove it and the agent still runs, just worse.

Being a sidecar does not keep a system out of that trap. A sidecar can grow just like a harness.

A recent paper, MemSidecar, is a good example [1]. Its sidecar is a separate process that decides when to hand memory to the agent, so the agent does not have to stop and look things up. That is a real problem, but it is a scheduling and latency fix, not a relevance fix. To make it work, the system binds memories to condition functions written by an LLM, and runs a second agent that predicts queries and prefetches results into a cache [1]. Each addition is reasonable. Together they make a harness again, one that runs beside the main loop instead of around it.

So the test is not where the system runs. It is whether its contract with the main loop stays small.

For the memory system in this series, that contract is four verbs from [Terms](/blog/2026/11/08/memory-systems-terms.html): Serve, Propose, Reconcile, and Dream. Serve admits only what is already required. Propose suggests a change. Reconcile accepts or rejects it. Dream works on Threads that are not in focus. None of them builds the prompt, calls a tool, or decides when the agent stops.

The strongest objection is that a small contract is a limit, and a memory system that cannot act will lose to one that can. Maybe. My claim is that the limit is the point. A contract that stays small is one the main loop can depend on, and one it can lose without breaking.

---

[1] Qijia Zhuang, Rui Liu, and Yuxiang Ren, ["Who Schedules Agent Memory? A Sidecar Approach to Long-Horizon Tasks"](https://arxiv.org/abs/2611.00779), arXiv 2611.00779, 2026

*[A philosophical exploration in memory systems](/blog/2026/11/08/memory-systems-introduction.html), part 22.* [Terms](/blog/2026/11/08/memory-systems-terms.html) · [Previous: No Surgical Fix](/blog/2026/11/27/memory-systems-no-surgical-fix.html) · [Next: Search Is Not Serve](/blog/2026/12/02/memory-systems-search-is-not-serve.html)
