---
layout: post
title: "Coding-Agent Harness Research VII: Approval Belongs to the Loader"
category: engineering
date: 2026-12-20 06:07:00 -0500
published: false
---

A new Git worktree gives an agent a place to work without changing the primary checkout. It also gives the same environment loader a new path. Direnv is right not to trust that path just because Git registered it. But a new path and new executable code are different events. The question is whether the operator already approved the code that would run.

Kit's checksum policy lets an operator pin the reviewed loader for one local clone [1]. The pin makes the decision precise, but maintaining it asks the operator to record the same decision twice: once when reviewing the loader, and again when updating the digest. The proposed follow-up keeps checksum pins working and gives operators an opt-in alternative [2]. After reviewing a revision, run native `direnv allow` once in the primary checkout. Kit can then reuse that explicit approval as each worktree is prepared. It does not visit existing worktrees in advance.

That reuse is deliberately asymmetric. A registered worktree on a branch must link directly to the primary checkout's `.envrc`, and native direnv must have explicitly approved the exact bytes. A directory whitelist is not evidence that anyone reviewed those bytes. A separate loader is ineligible even if it happens to match today; the operator can approve it manually outside this policy.

Changing the primary loader requires explicit approval of the new revision. A denial on either path blocks preparation. Denying the source later stops future reuse; it does not revoke a native approval already recorded for a worktree's own path.

The strongest objection is that even the exact same loader can behave differently in another checkout. It runs there, and it may source scripts that differ between branches. Neither an explicit approval nor a checksum makes those scripts equivalent. Reuse makes sense only when the code the loader delegates to is independently reviewed and controlled. Otherwise the loader is the wrong unit of trust.

Rungrid asks Kit to check a checkout override before startup hooks run or a live override changes [3]. That placement matters: by the time a service wrapper refuses a changed loader, the old service may already have stopped. In a disposable workspace, the earlier checksum-based integration blocked startup before the hook ran. Restoring the reviewed loader let the fixture service start in the selected worktree with the expected environment variable. A separate local test with direnv 2.37.1 exercised source approval in two linked worktrees. Both loaded the reviewed revision after a single approval. Changing the loader blocked preparation until the new bytes were explicitly approved at the source. These were disposable fixtures, not a live workspace.

---

[1] [Kit: approve worktree direnv loaders from user-pinned checksums](https://github.com/jamesonstone/kit/pull/326)<br>
[2] [Kit: reuse explicit primary checkout direnv approval in linked worktrees](https://github.com/jamesonstone/kit/pull/328)<br>
[3] [Rungrid: preflight trusted direnv activation before workspace startup](https://github.com/jamesonstone/rungrid/pull/93)
