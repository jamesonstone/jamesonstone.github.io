---
layout: post
title: "Memory Systems XXIII: Search Is Not Serve"
category: ai
date: 2026-12-02 16:00:00 -0500
---

Arjun Kumar's new essay [1] argues that an agent running SQL and full-text search over its own event log matches or beats the specialized memory systems, and gets better as models do. I agree with the part that matters most to me. I disagree about what a memory system is for.

The agreement first. The article's design is an immutable event log, with views derived from it that can be thrown away. I have been saying this since [The Lake](/blog/2026/11/08/memory-systems-the-lake.html): store the traces, because today's judgment about what to keep will be wrong. In [Memory Is a Process, Not a Taxonomy](/blog/2026/11/14/memory-systems-memory-is-a-process-not-a-taxonomy.html) I wrote: "The log is durable. The store is a cache." The article's hot cache, with references back to the log events and invalidation when a new event contradicts it, is that cache. The invalidation step is close to what I call Reconcile.

The strongest point is the dreaming result, and it touches a Dream I defend. On Continual Learning Bench, the authors report that a sleep-time wiki helped Sonnet 5.5 by +0.227 mean reward, but moved Opus 5.5 by -0.011 and GPT-6.1 Terra by -0.004 [1]. Those numbers are self-reported, and I take them seriously. My read is that they show something narrower than "dreaming doesn't help." Their Dreamer writes wiki pages and publishes an index that is injected into context [1]. That is a Dream that writes the store. Mine only [proposes](/blog/2026/11/08/memory-systems-threads.html): nothing becomes durable until Reconcile accepts it. So the result is evidence against a consolidator that compresses for recall. It is not evidence about a Dream that watches Threads the agent is not facing. I can't claim that Dream would have helped on their benchmark. My claim is only that it was not tested.

Where I disagree is the goal. The article says memory should maximise the epistemic value of search over the log [1]. I would say Serve is [withholding, not retrieval](/blog/2026/11/08/memory-systems-withholding.html). Search answers a query. It does nothing until the agent decides to look, and nearby is not the same as required. The article's five benchmarks test recall and transfer over a past [1]. None, as described, scores a system for what it left out. A memory that finds the right row when asked and one that keeps the stage clear are different things, and the benchmarks reward only the first.

The strongest objection to me is the one the article makes: every guess about what to keep loses information that a stronger model would have found. I agree, and it is why I keep the log. But a log you search is a tool. It does not decide what the scene requires.

---

[1] Arjun Kumar, ["The bitter lesson for agent memory"](https://hatchery.build/blog/the-bitter-lesson-for-agent-memory), Hatchery, Dec 2, 2026

*[A philosophical exploration in memory systems](/blog/2026/11/08/memory-systems-introduction.html), part 23.* [Terms](/blog/2026/11/08/memory-systems-terms.html) · [Previous: Sidecar and Harness](/blog/2026/12/01/memory-systems-sidecar-and-harness.html) · [Next: The Sidecar Pivot](/blog/2026/12/02/memory-systems-the-sidecar-pivot.html)
