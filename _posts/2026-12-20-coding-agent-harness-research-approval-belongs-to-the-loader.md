---
layout: post
title: "Coding-Agent Harness Research VII: Approval Belongs to the Loader"
category: engineering
date: 2026-12-20 06:07:00 -0500
published: false
---

A worktree is supposed to make it cheap to try something. Open a branch, start the service, and find out whether the change works. If a second worktree uses the same environment loader, approving that loader again adds a stop without a new loader decision.

Kit already let operators reuse that decision by pinning the loader's checksum [1]. The pin worked, but it was one more thing to maintain. With the follow-up, you can opt in for a clone, review the primary checkout's `.envrc`, and run `direnv allow` there once [2]. When Kit prepares a worktree linked to that same loader, it reuses the approval for those exact bytes. There's no second approval and no hash to copy. A changed loader calls for a new decision, not a new decision for every worktree.

That matters most when you switch between branches while a service is running. Rungrid asks Kit to check the selected checkout before startup hooks run or an override changes [3]. If the loader needs attention, you hear about it before Rungrid stops the old service.

In one disposable workspace, the preflight refused a changed loader before the startup hook ran. A separate local test with direnv 2.37.1 confirmed that one source approval activated two linked worktrees, and that one fresh approval at the source was enough after the loader changed.

This is deliberately a small convenience. Automatic reuse currently supports direnv 2.37.1 and direct links to the reviewed loader. Separate loaders, older approval stores, and other versions stay on the manual workflow. Review any code the loader sources separately. Denying the source stops future reuse; revoke existing worktree approvals at their own paths.

---

[1] [Kit: approve worktree direnv loaders from user-pinned checksums](https://github.com/jamesonstone/kit/pull/326)<br>
[2] [Kit: reuse explicit primary checkout direnv approval in linked worktrees](https://github.com/jamesonstone/kit/pull/328)<br>
[3] [Rungrid: preflight trusted direnv activation before workspace startup](https://github.com/jamesonstone/rungrid/pull/93)
