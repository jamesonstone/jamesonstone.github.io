---
layout: post
title: "Coding-Agent Harness Research V: An Assignee Is Part of Delivery"
date: 2026-12-03 16:15:00 -0500
category: engineering
---

An agent opens a pull request. CI passes. Who owns the next decision? In Kit's public repository, the assignment workflow failed before its first job while the same PR's checks ran normally [1]. GitHub's default event policy blocks `pull_request_target` on affected public repositories. An assignee was still present because the delivery process set one explicitly [2].

Assignment is part of creating a reviewable pull request. The agent preparing a PR already knows the human who owns the work. Kit's delivery rules require the agent to name that person when opening or reusing a PR. A second workflow would have to recover the same intent after the fact, under the repository permissions in force when it runs. That puts responsibility for the handoff in a process that can be delayed or skipped after the handoff appears complete.

Pull requests opened outside that flow still need a way to find an owner. Kit #316 keeps issue assignment on issue events and gives maintainers an on-demand sweep for unassigned open PRs [2]. A maintainer runs **Auto assign** on the default branch. The job reads the base repository through GitHub's API, so a fork's workflow approval does not determine whether the PR appears. It checks that the PR is still open and unassigned before writing. A human fork author can be eligible on their own PR even when GitHub omits them from the repository-wide assignee list, so the job checks the individual PR when needed.

The strongest objection is that manual dispatch asks maintainers to spend attention on work that ought to happen automatically. The hourly version would spend runner time in every participating repository even when there was nothing to assign, and a short-lived PR could still slip between scans. The case for stronger automation depends on a repository's intake volume and whether its maintainers want to operate an integration that receives PR events directly. Kit's default keeps that commitment with the repository.

Targeted reconcile updates the managed workflow, and `kit health` points out copies that still use the legacy event. Local tests exercised mock issue and PR assignment, fork-author eligibility, existing assignees, and the exact default-branch guard. The final PR head passed GitHub's lint, test, and project checks [3]. A live sweep on public and private repositories remains to be exercised after the workflow reaches the default branch.

---

[1] [Kit Auto assign run](https://github.com/jamesonstone/kit/actions/runs/47142443263) and [GitHub's default policy for the event](https://docs.github.com/en/actions/reference/security/securely-using-pull_request_target#default-policy-for-pull_request_target)<br>
[2] [Kit #316](https://github.com/jamesonstone/kit/pull/316), workflow migration and manual PR assignment<br>
[3] [GitHub Actions checks for Kit #316](https://github.com/jamesonstone/kit/actions/runs/47205035228)
