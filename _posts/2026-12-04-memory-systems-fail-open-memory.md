---
layout: post
title: "Memory Systems XXVIII: Fail-Open Memory"
category: ai
date: 2026-12-04 09:38:00 -0500
---

An empty Serve is not a bug. It is the correct degradation.

If a memory sidecar hangs, crashes, or disappears, the harness has to keep going. The model works with less context that step. It does not inherit a crash from an accessory process. That is the "just worse" from [Sidecar and Harness](/blog/2026/12/01/memory-systems-sidecar-and-harness.html), and [The Sidecar Pivot](/blog/2026/12/02/memory-systems-the-sidecar-pivot.html) made it a rule.

Serve is a bounded read over a local socket, with a hard latency budget: 50ms in the first tests. When the sidecar times out, crashes, or cannot be reached, the dataplane returns an empty Serve with a `degraded` flag and a short reason such as `timeout`, `crash`, or `unavailable`, and no error. The same holds while the sidecar is starting, draining, or restarting.

If Serve were a tool the model called, a failure would come back as a tool error, and the model would spend a step narrating it. Serve is not a tool. It arrives through the host's lifecycle hooks before each step, and it either delivers a small, reasoned set or withholds. A missing sidecar looks like a step where nothing was worth serving.

Reconcile and Dream run off the critical path, so they can lag. A stale catalog should yield a smaller Serve, not a blocked step. If the design only works when the slow half is caught up, the slow half was on the critical path all along.

Some memories are constraints. "Never run migrations against production" is one, and dropping it because a socket timed out is the wrong failure. That points to a boundary. Serve supplies context, not authority. A rule that must hold on every step belongs in the harness's own policy, where it fails closed, not in a sidecar that is allowed to be absent. A memory that is load-bearing for safety should be promoted out of memory.

Envoy's external authorization filter has a `failure_mode_allow` setting: when true, a request goes through even if the authorization service fails or returns a 5xx [1]. Authorization is a place where you usually want the opposite. Memory is a place where I want this.

What stays open is the budget and the log. What Serve latency is honest on a laptop, and how do you record degradation without the log turning into another memory system?

---

[1] Envoy, ["External Authorization (ext_authz) v3 API"](https://www.envoyproxy.io/docs/envoy/latest/api-v3/extensions/filters/http/ext_authz/v3/ext_authz.proto), Envoy documentation

*[A philosophical exploration in memory systems](/blog/2026/11/08/memory-systems-introduction.html), part 28.* [Terms](/blog/2026/11/08/memory-systems-terms.html) · [Previous: Narrow Evals, Narrow Conclusions](/blog/2026/12/03/memory-systems-narrow-evals-narrow-conclusions.html) · [Next: Four Verbs as a Sidecar ABI](/blog/2026/12/05/memory-systems-four-verbs-as-a-sidecar-abi.html)
