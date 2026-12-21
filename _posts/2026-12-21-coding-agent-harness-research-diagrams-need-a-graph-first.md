---
layout: post
title: "Coding-Agent Harness Research VIII: Diagrams Need a Graph First"
category: engineering
date: 2026-12-21 11:10:00 -0500
published: false
---

Ask two agents to draw the same service and you often get two pictures that cannot be compared. One invents a cache. Another uses a force-directed layout that moves every time the file is opened. A third animates the boxes instead of the data. The missing piece is not a prettier renderer. It is a shared, diffable model of the diagram's structure. That model does not by itself prove a named cache exists.

Kit previously had architecture rules for backend and frontend code, but no rule for architecture diagrams [1]. Pull request #330 adds a downstream `architecture-diagrams` rule. Agents first write a compact declarative graph: nodes, groups, edges, flow type, direction, and an optional sequence phase. Then they render a static inline SVG with fixed coordinates, rounded-rectangle nodes, orthogonal or cubic connectors, and semantic colors for synchronous, asynchronous, storage, and external flow. The rule tells the agent to inspect repository evidence and to mark unknown or proposed parts. An agent can still invent a node in the graph. The gain is a record a reviewer can check against the code.

The motion stays on the connectors. Nodes and base lines do not move. Direction appears as marching dashes, optional packet dots, and staggered timing. A `prefers-reduced-motion` rule stops the animation and leaves the static arrows. One golden SVG in the rule is the canonical example.

The tradeoff is deliberate. A standalone spec-to-SVG renderer would make the pictures more uniform, but it would freeze a visual grammar before agents had used it on real systems. The rule keeps the graph tool-neutral so a later renderer can consume the same model. Until then, consistency and factual accuracy both depend on agents following the rule, not on a compiler that checks the graph against the repository.

Local checks on the Kit branch passed: formatting, vet, lint, `go test ./...`, build, and `kit check --project`. Distribution tests cover fresh init and reconcile. A headless Chrome screenshot confirmed the golden layout after connectors were rerouted around nodes. Hosted Kit CI jobs `lint`, `test`, and `project-check` passed on the pull request head. What remains untested is live reduced-motion behavior in a browser, whether agents follow the rule on a real architecture task, and downstream `kit reconcile` in a consumer repository.

---

[1] [Kit #330](https://github.com/jamesonstone/kit/pull/330), animated SVG architecture diagram ruleset
