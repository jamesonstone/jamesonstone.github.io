---
layout: post
title: "Memory Systems XXXIII: Polyglot Sidecars, One Dataplane"
category: ai
date: 2026-12-07 10:00:00 -0500
---

The dataplane is Go. The Nightingale memory sidecar is Python. Each process got the language its job wants.

The dataplane's job is restart, sockets, and the latency budget from [Fail-Open Memory](/blog/2026/12/04/memory-systems-fail-open-memory.html). A Go supervisor starts each sidecar, waits for it to be ready, drains it, stops it, and restarts it with backoff when it crashes. While a sidecar is starting, draining, or crashed, Serve comes back empty and marked degraded. That work wants a compiled supervisor.

The memory sidecar's job is the experiment. The memory specs already chose Python, and the loop that will hold Serve, Propose, Reconcile, and Dream should stay easy to change while the ideas behind it are still moving.

That split is the Unix lesson applied to LLM accessories. The first maxim in the 1978 Unix foreword is "Make each program do one thing well" [1]. One process. One job. One language if that language fits the job. The second maxim is to expect the output of every program to become the input to another, as yet unknown, program [1]. That is the part that makes polyglot possible.

What the processes share is the mesh ABI, not a runtime. It is newline-delimited JSON over a Unix domain socket. A Serve request carries a version, an id, a Thread, and an optional scene. The response carries an ordered list of Operations, which may be empty, a degraded flag, and a short reason such as `timeout` or `crash`. Every sidecar answers `hello`, `health`, and `serve`. Sidecars see mesh types only, never a provider's HTTP request body. [Four Verbs as a Sidecar ABI](/blog/2026/12/05/memory-systems-four-verbs-as-a-sidecar-abi.html) made the case for the verbs. This is the wire they travel on.

Polyglot only works if the contract is smaller than either codebase. The moment sidecars import each other's frameworks, you have rebuilt a monorepo harness with extra steps. It is also why the in-process option lost. A library loaded into the harness turns a sidecar crash into a harness crash, and it makes a Go dataplane hosting Python memory awkward.

The cost is real: two toolchains, two test suites, and two sets of failure modes for one person to keep in their head. One language would be simpler today. But that simplicity would be borrowed. A shared runtime makes it cheap to reach across the boundary, and every reach makes the contract larger, which is the growth [Sidecar and Harness](/blog/2026/12/01/memory-systems-sidecar-and-harness.html) warned about. A second language makes the boundary expensive to cross, and that pressure helps keep it small.

What stays open is when a second sidecar appears for real, and what the first non-memory sidecar is that earns its own process.

---

[1] M. D. McIlroy, E. N. Pinson, and B. A. Tague, "UNIX Time-Sharing System: Foreword," *The Bell System Technical Journal* 57, no. 6 (July–August 1978)

*[A philosophical exploration in memory systems](/blog/2026/11/08/memory-systems-introduction.html), part 33.* [Terms](/blog/2026/11/08/memory-systems-terms.html) · [Previous: Don't Undervalue the Classifier](/blog/2026/12/06/memory-systems-dont-undervalue-the-classifier.html) · [Next: A Map That Included Everything](/blog/2026/12/12/memory-systems-a-map-that-included-everything.html)
