---
layout: post
title: "Coding-Agent Harness Research VIII: Diagrams Need a Graph First"
category: engineering
date: 2026-12-21 11:10:00 -0500
published: false
---

Ask two agents to draw the same service and you often get two pictures that cannot be compared. One invents a cache. Another uses a force-directed layout that moves every time the file is opened. A third animates the boxes instead of the data. The missing piece is not a prettier renderer. It is a shared, diffable model of the diagram's structure. That model does not by itself prove a named cache exists.

Kit previously had architecture rules for backend and frontend code, but no rule for architecture diagrams [1]. Pull request #330 adds a downstream `architecture-diagrams` rule. Agents first write a compact declarative graph: nodes, groups, edges, flow type, direction, and an optional sequence phase. Then they render a static inline SVG with fixed coordinates, rounded-rectangle nodes, orthogonal or cubic connectors, and semantic colors for synchronous, asynchronous, storage, and external flow. The rule tells the agent to inspect repository evidence and to mark unknown or proposed parts. An agent can still invent a node in the graph. The gain is a record a reviewer can check against the code.

The motion stays on the connectors. Nodes and base lines do not move. Direction appears as marching dashes, optional packet dots, and staggered timing. A `prefers-reduced-motion` rule stops the animation and leaves the static arrows. The golden `order-intake` SVG below is the canonical example. Its `oi` prefix keeps classes, markers, and paths unique when more than one diagram shares a page.

<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 920 400" width="920" height="400" role="img" aria-labelledby="oi-title oi-desc">
  <title id="oi-title">Order intake architecture with directional data flow</title>
  <desc id="oi-desc">A browser sends a synchronous request to an API. The API writes to Postgres, publishes to a queue, a worker consumes the event, and the worker calls a partner API. A staggered response returns to the browser.</desc>
  <style>
    .oi-canvas { fill: #FFFFFF; }
    .oi-group { fill: #F5F5F5; stroke: #D4D4D4; stroke-width: 1; }
    .oi-group-label { fill: #525252; font: 600 11px Inter, ui-sans-serif, system-ui, sans-serif; letter-spacing: 0.04em; }
    .oi-node { fill: #FFFFFF; stroke: #171717; stroke-width: 1.25; }
    .oi-node-label { fill: #171717; font: 600 13px Inter, ui-sans-serif, system-ui, sans-serif; }
    .oi-node-kind { fill: #525252; font: 500 10px Inter, ui-sans-serif, system-ui, sans-serif; }
    .oi-edge { fill: none; stroke-width: 2; stroke-linecap: round; stroke-linejoin: round; }
    .oi-edge-base { fill: none; stroke-width: 2; stroke-linecap: round; stroke-linejoin: round; opacity: 0.28; }
    .oi-flow { stroke-dasharray: 7 9; animation: oi-march 1.1s linear infinite; }
    .oi-sync { stroke: #1D4ED8; }
    .oi-async { stroke: #B45309; }
    .oi-storage { stroke: #047857; }
    .oi-external { stroke: #6D28D9; }
    .oi-packet { opacity: 1; offset-rotate: 0deg; animation: oi-travel 2.2s linear infinite; }
    .oi-packet-sync { fill: #1D4ED8; }
    .oi-packet-async { fill: #B45309; }
    .oi-packet-storage { fill: #047857; }
    .oi-packet-external { fill: #6D28D9; }
    .oi-legend { fill: #525252; font: 500 11px Inter, ui-sans-serif, system-ui, sans-serif; }
    @keyframes oi-march { to { stroke-dashoffset: -16; } }
    @keyframes oi-travel { from { offset-distance: 0%; } to { offset-distance: 100%; } }
    @media (prefers-reduced-motion: reduce) {
      .oi-flow { animation: none; stroke-dasharray: none; }
      .oi-packet { display: none; animation: none; }
    }
  </style>
  <defs>
    <marker id="oi-arrow-sync" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="7" markerHeight="7" orient="auto-start-reverse">
      <path d="M 0 0 L 10 5 L 0 10 z" fill="#1D4ED8"/>
    </marker>
    <marker id="oi-arrow-async" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="7" markerHeight="7" orient="auto-start-reverse">
      <path d="M 0 0 L 10 5 L 0 10 z" fill="#B45309"/>
    </marker>
    <marker id="oi-arrow-storage" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="7" markerHeight="7" orient="auto-start-reverse">
      <path d="M 0 0 L 10 5 L 0 10 z" fill="#047857"/>
    </marker>
    <marker id="oi-arrow-external" viewBox="0 0 10 10" refX="9" refY="5" markerWidth="7" markerHeight="7" orient="auto-start-reverse">
      <path d="M 0 0 L 10 5 L 0 10 z" fill="#6D28D9"/>
    </marker>
  </defs>
  <rect class="oi-canvas" x="0" y="0" width="920" height="400" fill="#FFFFFF"/>
  <rect class="oi-group" x="20" y="20" width="190" height="320" rx="12" fill="#F5F5F5" stroke="#D4D4D4" stroke-width="1"/>
  <text class="oi-group-label" x="36" y="42" fill="#525252" font-family="Inter, ui-sans-serif, system-ui, sans-serif" font-size="11" font-weight="600">CLIENT</text>
  <rect class="oi-group" x="230" y="20" width="430" height="320" rx="12" fill="#F5F5F5" stroke="#D4D4D4" stroke-width="1"/>
  <text class="oi-group-label" x="246" y="42" fill="#525252" font-family="Inter, ui-sans-serif, system-ui, sans-serif" font-size="11" font-weight="600">APPLICATION</text>
  <rect class="oi-group" x="680" y="20" width="220" height="320" rx="12" fill="#F5F5F5" stroke="#D4D4D4" stroke-width="1"/>
  <text class="oi-group-label" x="696" y="42" fill="#525252" font-family="Inter, ui-sans-serif, system-ui, sans-serif" font-size="11" font-weight="600">DATA AND PARTNERS</text>
  <path id="oi-path-request-base" class="oi-edge-base oi-sync" d="M 185 184 H 214 V 90 H 255" fill="none" stroke="#1D4ED8" stroke-width="2" opacity="0.28"/>
  <path id="oi-path-request" class="oi-edge oi-flow oi-sync" d="M 185 184 H 214 V 90 H 255" fill="none" stroke="#1D4ED8" stroke-width="2" marker-end="url(#oi-arrow-sync)"/>
  <circle class="oi-packet oi-packet-sync" cx="0" cy="0" r="4" fill="#1D4ED8" opacity="0" aria-hidden="true" style="offset-path: path('M 185 184 H 214 V 90 H 255')"/>
  <path id="oi-path-response-base" class="oi-edge-base oi-sync" d="M 255 106 H 222 V 212 H 185" fill="none" stroke="#1D4ED8" stroke-width="2" opacity="0.28"/>
  <path id="oi-path-response" class="oi-edge oi-flow oi-sync" d="M 255 106 H 222 V 212 H 185" fill="none" stroke="#1D4ED8" stroke-width="2" marker-end="url(#oi-arrow-sync)" style="animation-delay: 1.75s"/>
  <circle class="oi-packet oi-packet-sync" cx="0" cy="0" r="4" fill="#1D4ED8" opacity="0" aria-hidden="true" style="offset-path: path('M 255 106 H 222 V 212 H 185'); animation-delay: 1.75s"/>
  <path id="oi-path-persist-base" class="oi-edge-base oi-storage" d="M 405 98 H 715" fill="none" stroke="#047857" stroke-width="2" opacity="0.28"/>
  <path id="oi-path-persist" class="oi-edge oi-flow oi-storage" d="M 405 98 H 715" fill="none" stroke="#047857" stroke-width="2" marker-end="url(#oi-arrow-storage)" style="animation-delay: 0.35s"/>
  <circle class="oi-packet oi-packet-storage" cx="0" cy="0" r="4" fill="#047857" opacity="0" aria-hidden="true" style="offset-path: path('M 405 98 H 715'); animation-delay: 0.35s"/>
  <path id="oi-path-publish-base" class="oi-edge-base oi-async" d="M 330 126 V 188 H 530 V 250" fill="none" stroke="#B45309" stroke-width="2" opacity="0.28"/>
  <path id="oi-path-publish" class="oi-edge oi-flow oi-async" d="M 330 126 V 188 H 530 V 250" fill="none" stroke="#B45309" stroke-width="2" marker-end="url(#oi-arrow-async)" style="animation-delay: 0.7s"/>
  <circle class="oi-packet oi-packet-async" cx="0" cy="0" r="4" fill="#B45309" opacity="0" aria-hidden="true" style="offset-path: path('M 330 126 V 188 H 530 V 250'); animation-delay: 0.7s"/>
  <path id="oi-path-consume-base" class="oi-edge-base oi-async" d="M 455 278 H 405" fill="none" stroke="#B45309" stroke-width="2" opacity="0.28"/>
  <path id="oi-path-consume" class="oi-edge oi-flow oi-async" d="M 455 278 H 405" fill="none" stroke="#B45309" stroke-width="2" marker-end="url(#oi-arrow-async)" style="animation-delay: 1.05s"/>
  <circle class="oi-packet oi-packet-async" cx="0" cy="0" r="4" fill="#B45309" opacity="0" aria-hidden="true" style="offset-path: path('M 455 278 H 405'); animation-delay: 1.05s"/>
  <path id="oi-path-partner-call-base" class="oi-edge-base oi-external" d="M 330 306 C 330 328, 790 328, 790 306" fill="none" stroke="#6D28D9" stroke-width="2" opacity="0.28"/>
  <path id="oi-path-partner-call" class="oi-edge oi-flow oi-external" d="M 330 306 C 330 328, 790 328, 790 306" fill="none" stroke="#6D28D9" stroke-width="2" marker-end="url(#oi-arrow-external)" style="animation-delay: 1.4s"/>
  <circle class="oi-packet oi-packet-external" cx="0" cy="0" r="4" fill="#6D28D9" opacity="0" aria-hidden="true" style="offset-path: path('M 330 306 C 330 328, 790 328, 790 306'); animation-delay: 1.4s"/>
  <rect class="oi-node" x="45" y="168" width="140" height="56" rx="10" fill="#FFFFFF" stroke="#171717" stroke-width="1.25"/>
  <text class="oi-node-label" x="115" y="192" text-anchor="middle" fill="#171717" font-family="Inter, ui-sans-serif, system-ui, sans-serif" font-size="13" font-weight="600">Browser</text>
  <text class="oi-node-kind" x="115" y="208" text-anchor="middle" fill="#525252" font-family="Inter, ui-sans-serif, system-ui, sans-serif" font-size="10" font-weight="500">client</text>
  <rect class="oi-node" x="255" y="70" width="150" height="56" rx="10" fill="#FFFFFF" stroke="#171717" stroke-width="1.25"/>
  <text class="oi-node-label" x="330" y="94" text-anchor="middle" fill="#171717" font-family="Inter, ui-sans-serif, system-ui, sans-serif" font-size="13" font-weight="600">Orders API</text>
  <text class="oi-node-kind" x="330" y="110" text-anchor="middle" fill="#525252" font-family="Inter, ui-sans-serif, system-ui, sans-serif" font-size="10" font-weight="500">service</text>
  <rect class="oi-node" x="255" y="250" width="150" height="56" rx="10" fill="#FFFFFF" stroke="#171717" stroke-width="1.25"/>
  <text class="oi-node-label" x="330" y="274" text-anchor="middle" fill="#171717" font-family="Inter, ui-sans-serif, system-ui, sans-serif" font-size="13" font-weight="600">Fulfillment</text>
  <text class="oi-node-kind" x="330" y="290" text-anchor="middle" fill="#525252" font-family="Inter, ui-sans-serif, system-ui, sans-serif" font-size="10" font-weight="500">worker</text>
  <rect class="oi-node" x="455" y="250" width="150" height="56" rx="10" fill="#FFFFFF" stroke="#171717" stroke-width="1.25"/>
  <text class="oi-node-label" x="530" y="274" text-anchor="middle" fill="#171717" font-family="Inter, ui-sans-serif, system-ui, sans-serif" font-size="13" font-weight="600">Order events</text>
  <text class="oi-node-kind" x="530" y="290" text-anchor="middle" fill="#525252" font-family="Inter, ui-sans-serif, system-ui, sans-serif" font-size="10" font-weight="500">queue</text>
  <rect class="oi-node" x="715" y="70" width="150" height="56" rx="10" fill="#FFFFFF" stroke="#171717" stroke-width="1.25"/>
  <text class="oi-node-label" x="790" y="94" text-anchor="middle" fill="#171717" font-family="Inter, ui-sans-serif, system-ui, sans-serif" font-size="13" font-weight="600">Postgres</text>
  <text class="oi-node-kind" x="790" y="110" text-anchor="middle" fill="#525252" font-family="Inter, ui-sans-serif, system-ui, sans-serif" font-size="10" font-weight="500">store</text>
  <rect class="oi-node" x="715" y="250" width="150" height="56" rx="10" fill="#FFFFFF" stroke="#171717" stroke-width="1.25"/>
  <text class="oi-node-label" x="790" y="274" text-anchor="middle" fill="#171717" font-family="Inter, ui-sans-serif, system-ui, sans-serif" font-size="13" font-weight="600">Partner API</text>
  <text class="oi-node-kind" x="790" y="290" text-anchor="middle" fill="#525252" font-family="Inter, ui-sans-serif, system-ui, sans-serif" font-size="10" font-weight="500">external</text>
  <circle cx="36" cy="364" r="5" fill="#1D4ED8"/>
  <text class="oi-legend" x="48" y="368" fill="#525252" font-family="Inter, ui-sans-serif, system-ui, sans-serif" font-size="11" font-weight="500">sync request/response</text>
  <circle cx="210" cy="364" r="5" fill="#B45309"/>
  <text class="oi-legend" x="222" y="368" fill="#525252" font-family="Inter, ui-sans-serif, system-ui, sans-serif" font-size="11" font-weight="500">async event/stream</text>
  <circle cx="384" cy="364" r="5" fill="#047857"/>
  <text class="oi-legend" x="396" y="368" fill="#525252" font-family="Inter, ui-sans-serif, system-ui, sans-serif" font-size="11" font-weight="500">storage/persistence</text>
  <circle cx="560" cy="364" r="5" fill="#6D28D9"/>
  <text class="oi-legend" x="572" y="368" fill="#525252" font-family="Inter, ui-sans-serif, system-ui, sans-serif" font-size="11" font-weight="500">external integration</text>
</svg>

![Order intake golden diagram in normal animated mode.](/assets/images/blog/2026-12-21-coding-agent-harness-research-diagrams-need-a-graph-first-order-intake.png)

![Order intake golden diagram with prefers-reduced-motion enabled.](/assets/images/blog/2026-12-21-coding-agent-harness-research-diagrams-need-a-graph-first-order-intake-reduced-motion.png)

![Incident triage golden diagram with reverse, bidirectional, and labeled edges across all four flow types.](/assets/images/blog/2026-12-21-coding-agent-harness-research-diagrams-need-a-graph-first-incident-triage.png)

The tradeoff is deliberate. A standalone spec-to-SVG renderer would make the pictures more uniform, but it would freeze a visual grammar before agents had used it on real systems. The rule keeps the graph tool-neutral so a later renderer can consume the same model. Until then, consistency and factual accuracy both depend on agents following the rule, not on a compiler that checks the graph against the repository.

Local checks on the Kit branch passed: formatting, vet, lint, `go test ./...`, build, and `kit check --project`. Distribution tests cover fresh init and reconcile. A headless Chrome screenshot confirmed the golden layout after connectors were rerouted around nodes. Hosted Kit CI jobs `lint`, `test`, and `project-check` passed on the pull request head. Live `prefers-reduced-motion` behavior and running the rule on multi-group architecture tasks have been verified. What remains untested is downstream `kit reconcile` in a consumer repository.

---

[1] [Kit #330](https://github.com/jamesonstone/kit/pull/330), animated SVG architecture diagram ruleset
