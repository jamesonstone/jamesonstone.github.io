---
layout: post
title: "The Deployment Monolith"
category: engineering
date: 2026-12-24 12:00:00 -0500
---

A distributed architecture is not modular if it is developed, deployed, and operated as a monolith. Separate services are supposed to let a team build, test, release, and roll back one piece without coordinating with the rest of the system [1]. A centralized deployment orchestrator takes that back. The services stay separate on the diagram, while changing them collapses into one bottleneck.

This is easy to miss, because the orchestrator rarely forbids a single-service release. A scoped path usually exists. On paper, that sounds like independence. In practice, it is coordinated deployment with a narrower blast radius.

A single-service update still starts in a central pin file, runs through shared packaging, and rolls out through a shared host operator and a fleet-wide lock. Recovering a failed update then needs journals and retry flags of its own. Components marked independent still sit in the central manifest. The complexity does not disappear. It moves out of application code and into an operational layer every engineer has to navigate.

That shared machinery is also a shared failure domain. One runtime, one image store, and one release lock mean a full disk or a wedged container daemon can interrupt applications that had no reason to fail together.

Local development shows the tax sooner. If the default setup needs the orchestrator checkout, pinned repositories, and a stack of unrelated services, fast feedback dies. Standalone targets may exist, but ordinary work gets pulled back into bootstrapping services the engineer did not come to change.

Unnecessary service boundaries add to it. Each extra service multiplies authentication, monitoring, and change control, and each extra database multiplies backups, migrations, and recovery. Splitting domains that belong together, then joining them again with a centralized deployer, keeps the worst of both designs.

Shared infrastructure such as identity, observability, and an optional integration environment is still useful. The distinction is optional shared infrastructure versus mandatory deployment coupling. An integration environment should be available for cross-service tests, not required to run a local server or ship a small fix.

Independence is straightforward, including in a regulated setting. An engineer should develop and test one service locally with hot reload. Each service should build once into an immutable artifact [2], promote that artifact without rebuilding, and release or roll back while the others stay put. Contracts should be versioned, with generated clients checked in CI, and business workflows should be orchestrated separately from deployment. That separation is what lets one system be replaced without losing the workflows around it or breaking internal or customer contracts, and what lets a weak system stay until it is ready to be replaced. It only holds if the deployment layer is not later changed to pull those systems back into one release pattern.

Implementation is increasingly cheap. Architectural judgment, deciding what should exist and what complexity an organization can carry, is scarce. Tooling should remove complexity, not relocate it.

The case for a central deployment layer is that a small team gets one place to pin a known-good combination of services. That safety is borrowed against future speed. Pinning everything together hides broken contracts behind synchronized releases and slows narrow fixes until the release queue becomes the hazard. Coherence should come from versioned contracts, immutable artifacts, and automated workflow checks, not from one deployment gate.

---

[1] Sam Newman, *Building Microservices*, 2nd ed., O'Reilly Media, 2021 (independent deployability as the defining constraint of a microservice architecture). https://samnewman.io/books/building_microservices_2nd_edition/<br>
[2] SLSA (Supply-chain Levels for Software Artifacts), "Build Provenance Specification v1.2." https://slsa.dev/spec/v1.2/build-provenance
