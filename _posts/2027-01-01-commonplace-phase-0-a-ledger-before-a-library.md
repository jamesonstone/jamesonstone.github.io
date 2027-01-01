---
layout: post
title: "Commonplace, Phase 0: A Ledger Before a Library"
category: ai
date: 2027-01-01 13:31:00 -0500
---

I've started building Commonplace, a public library of AI research claims under InExoAI. The goal isn't to justify the product's own existence. It's a test bed for learning: a place to test memory systems, ingestion pipelines, and ML and AI techniques on real data. It's also where the [Memory Systems](/blog/2026/11/08/memory-systems-introduction.html) ideas of Propose, Reconcile, and Serve meet something other than an agent's context.

Phase 0 doesn't search, rank, or publish. It asks one question: what is the smallest durable record that can hold a claim without pretending the claim is already true?

A claim is an assertion about the world, not a document. The document is evidence. The assertion can be proposed, reviewed, checked, retracted, or resolved, and each of those is an event. Store only the latest paragraph and you lose the path that produced it.

So the record is an append-only log, like a lab notebook. You don't erase a line because a later experiment disagreed. You write the disagreement on the next line. The pattern has a name, event sourcing: every change is stored as an event, and current state is whatever you get by replaying them [1]. That is the foundation for repeatability and testing in the architecture. Any view can be thrown away and rebuilt from the same history, and a new technique can be tested against exactly the events the old one saw. It's also the idea from [The Lake](/blog/2026/11/08/memory-systems-the-lake.html): keep the traces, because today's judgment about what matters will be wrong. Each event type gets its own schema, so a validator can refuse a bad record before it becomes history. Claims wait in a review queue until a person accepts them, so publication is a later event, not a side effect of ingest.

The first seed is 110 claims from Sebastian Raschka's "The State of LLMs 2026" [2]. All 110 are still pending, because what a source said isn't a checked finding. I keep metadata, links, short quotes, and hashes, not full texts. When the seed didn't fit a cleaner schema, I changed the schema instead of rewriting the seed.

This is a lot of ceremony for a reading list, and a spreadsheet would work in an afternoon. But the goal isn't a reading list. It's learning how claims move through a system, and a spreadsheet would hide exactly the parts I want to study.

Phase 1 builds a searchable copy of the log, with the log still as the source of truth.

---

[1] Martin Fowler, "Event Sourcing," December 12, 2005. https://martinfowler.com/eaaDev/EventSourcing.html<br>
[2] Sebastian Raschka, "The State of LLMs 2026: What Changed, What Worked, and What's Next," *Ahead of AI*, December 31, 2026. https://magazine.sebastianraschka.com/p/the-state-of-llms-2026
