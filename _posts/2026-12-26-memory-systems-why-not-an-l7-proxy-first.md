---
layout: post
title: "Memory Systems XL: Why Not an L7 Proxy First"
category: ai
date: 2026-12-26 08:00:00 -0500
---

A transparent L7 proxy for LLM calls is seductive. Point the agent at it and every model call passes through. The proxy injects context on the way out. No harness changes, no hooks, no adapters.

It is the wrong first architecture for Nightingale. Local coding agents already sign in through their own CLIs, and they already expose lifecycle hooks. Proxying them trades working credentials for HTTP theater. The proxy has to sit between the agent and its provider, carry whatever auth the CLI already handled, and open each request body to find a place to put the memory. That pulls provider schemas, Anthropic's and OpenAI's, into the critical path, and every change to them becomes Nightingale's problem.

The service mesh makes the proxy look like the obvious move. Envoy describes itself as an L7 proxy, a self-contained process that runs alongside every application server [1], and [The Mesh Metaphor](/blog/2026/12/03/memory-systems-the-mesh-metaphor.html) borrowed the mesh's split between data plane and control plane. But what carried over was the split and the process boundary, not the proxy.

So the mesh contract stays on Unix domain sockets. Hooks speak it before a step. The CLI speaks it where no hook exists. Sidecars see mesh types only, never a provider's request body, as [Polyglot Sidecars, One Dataplane](/blog/2026/12/07/memory-systems-polyglot-sidecars-one-dataplane.html) laid out. When a proxy becomes useful, it attaches as one more client of that contract, translating an HTTP call into a Serve request and back. The sidecars do not change.

Deferral is not rejection. It is order. First prove fail-open Serve and the [four-verb ABI](/blog/2026/12/05/memory-systems-four-verbs-as-a-sidecar-abi.html) locally, where the latency budget is easy to see. Then decide whether an Envoy-shaped proxy is a packaging choice or a new host surface. The spec already treats a full container mesh as later packaging of the local design. The proxy gets the same order.

The best case for building the proxy first is coverage. [Hooks Do Not Share a Lifecycle](/blog/2026/12/06/memory-systems-hooks-do-not-share-a-lifecycle.html) admitted that hooks don't line up across hosts, and some hosts have none. There, Serve waits for the model to call a tool. A proxy would see every model call on any host that lets you change its endpoint, without asking the model to cooperate. That is a real advantage, and it is why the proxy is deferred and not rejected. The distinction I want to hold is narrower: the proxy is an adapter, not the architecture. Built first, the provider schema becomes the contract by default, and the small contract has to be pried out of it later.

What stays open is which harnesses will never grow hooks, and whether that set is large enough to force the proxy earlier than I want.

---

[1] Envoy, ["What is Envoy"](https://www.envoyproxy.io/docs/envoy/latest/intro/what_is_envoy), Envoy documentation

*[A philosophical exploration in memory systems](/blog/2026/11/08/memory-systems-introduction.html), part 40.* [Terms](/blog/2026/11/08/memory-systems-terms.html) · [Previous: One of the Threads](/blog/2026/12/25/memory-systems-one-of-the-threads.html)
