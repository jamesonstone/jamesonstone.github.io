---
layout: post
title: "Memory Systems XXX: Hooks Without Capture"
category: ai
date: 2026-12-06 10:00:00 -0500
---

Pre-step Serve wants a lifecycle hook, not a tool call. The model should not have to remember to ask for memory. The harness should ask before the step.

[The Sidecar Pivot](/blog/2026/12/02/memory-systems-the-sidecar-pivot.html) made that case, and [Fail-Open Memory](/blog/2026/12/04/memory-systems-fail-open-memory.html) covered what happens when the sidecar is gone. This part is about what the hook is not allowed to do.

Hooks see everything: every prompt, every tool result, every edit. The temptation is auto-capture. The hook is already there, so let it write down whatever looks worth keeping. Nightingale refuses it.

The rule is narrow. Hooks may Serve, and they may post Evidence after a step: served, applied, helped, contradicted. They never Propose. Propose stays explicit, through the CLI or a thin MCP front door, and a test checks that the hook stub never Proposes on its own. [eBPF and the Sidecar](/blog/2026/12/02/memory-systems-ebpf-and-the-sidecar.html) gave the same answer to the same pull.

That split keeps System 1 fast and System 2 honest [1]. Serve is a bounded read with no decision in it about what deserves to be remembered. Propose is where that decision lives, and it should be explicit and traceable, not a side effect of the hook being in the room. Capture is a judgment, and judgment is not free infrastructure.

Evidence comes from the hook too, but it points the other way. It reports on Operations that already exist. A hook can say "this helped." It cannot say "remember this."

The fair pushback is coverage: some useful facts will never be proposed, and auto-capture would catch them. Still, a missed fact costs less than an unjudged one. A missed fact can be Proposed later. A captured fact is already in the store, and Reconcile has to clean up after a decision nobody made.

What stays open is the thinnest hook adapter that still delivers Serve before the model decides, and how to test hosts that only offer CLI Serve, where the read happens only if the host remembers to make it.

---

[1] Daniel Kahneman, *Thinking, Fast and Slow* (Farrar, Straus and Giroux, 2011)

*[A philosophical exploration in memory systems](/blog/2026/11/08/memory-systems-introduction.html), part 30.* [Terms](/blog/2026/11/08/memory-systems-terms.html) · [Previous: Four Verbs as a Sidecar ABI](/blog/2026/12/05/memory-systems-four-verbs-as-a-sidecar-abi.html) · [Next: Hooks Do Not Share a Lifecycle](/blog/2026/12/06/memory-systems-hooks-do-not-share-a-lifecycle.html)
