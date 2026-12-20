---
layout: post
title: "Coding-Agent Harness Research VII: Approval Belongs to the Loader"
category: engineering
date: 2026-12-20 06:07:00 -0500
published: false
---

A new Git worktree gives an agent a place to work without changing the primary checkout. It also gives the same environment loader a new path. Direnv is right not to trust that path just because it is new. But the question the operator cares about is narrower: is this the same loader I already reviewed?

The proposed Kit change lets an operator pin the loader's checksum in a local policy for that clone [1]. A registered worktree on a branch can reuse that decision only when its loader matches. A different file does not inherit the approval, and Kit preserves an explicit denial. The checksum covers the loader, not whatever code it may source. An unchanged loader can behave differently if a script it sources changes. I would only reuse approval when that code is independently reviewed and controlled. If it can change with the worktree, review it again rather than relying on the loader checksum.

Rungrid asks Kit to check an override before startup hooks run or a live override changes [2]. That placement is what makes the check useful. A service wrapper can refuse to start with a changed loader, but by then the old service may already have stopped.

In a disposable workspace, changing the loader blocked startup before the hook ran. Restoring the reviewed file let the service start in the selected worktree with the expected environment variable. This was a local check with direnv 2.37.1, not a test against a live workspace or a claim about other direnv versions. The point is to reuse a narrow decision without silently broadening it.

---

[1] [Kit: approve worktree direnv loaders from user-pinned checksums](https://github.com/jamesonstone/kit/pull/326)<br>
[2] [Rungrid: preflight trusted direnv activation before workspace startup](https://github.com/jamesonstone/rungrid/pull/93)
