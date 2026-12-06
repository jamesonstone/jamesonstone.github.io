---
layout: post
title: "Memory Systems XXIX: Four Verbs as a Sidecar ABI"
category: ai
date: 2026-12-05 10:00:00 -0500
---

Serve, Propose, Reconcile, and Dream are not only memory theory. They are the sidecar's ABI.

An application binary interface is the low-level contract compiled code depends on, as opposed to an API, which is a contract at the source level [1]. I am borrowing the word for the fixed contract every process around the sidecar has to speak.

[Sidecar and Harness](/blog/2026/12/01/memory-systems-sidecar-and-harness.html) named the risk: every new capability goes into the wrapper, and the wrapper becomes the product. The defense is a small contract. Any capability that wants in has to say whether it is Serve, Propose, Reconcile, or Dream. If it is none of them, it is another sidecar or it is harness work.

The verbs do not sit in the same place. Serve is the only one on the critical path: a bounded read before each step that returns an empty set when the sidecar fails, as in [Fail-Open Memory](/blog/2026/12/04/memory-systems-fail-open-memory.html). Propose is how anything enters, and it is asynchronous. Reconcile and Dream run inside the sidecar, and the host sees their results only on the next Serve. The host depends on two verbs.

The wire is boring on purpose: versioned, newline-delimited JSON over a Unix socket. A Serve returns an ordered list of Operations, which may be empty, plus a `degraded` flag. Hooks, a CLI, and an optional MCP front door all speak the same verbs and no more, and a test rejects any surface that adds one.

Four verbs can look like a ceiling. Ranking hints, prefetch, and scheduling will fit badly. A bad fit is information: the capability belongs in another process or in the harness, and the contract should not grow to hold it.

One message is still unsettled. Evidence (served, applied, helped, contradicted) comes back from the host after a step and never creates Operations. Whether that keeps it out of the verb count, or makes it a fifth verb in disguise, is still open.

---

[1] Wikipedia, ["Application binary interface"](https://en.wikipedia.org/wiki/Application_binary_interface)

*[A philosophical exploration in memory systems](/blog/2026/11/08/memory-systems-introduction.html), part 29.* [Terms](/blog/2026/11/08/memory-systems-terms.html) · [Previous: Fail-Open Memory](/blog/2026/12/04/memory-systems-fail-open-memory.html) · [Next: Hooks Without Capture](/blog/2026/12/06/memory-systems-hooks-without-capture.html)
