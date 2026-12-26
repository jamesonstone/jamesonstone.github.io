---
layout: post
title: "Coding-Agent Harness Research IX: Scope Carries Authority"
category: engineering
date: 2026-12-26 15:25:00 -0500
---

A repository rule made every pull request depend on a second agent. A separate review can catch errors the author missed. Making it mandatory also made delegation a prerequisite for opening even a small change. A host that supports editing, testing, and opening pull requests could still strand a verified patch because that particular conversation could not launch another agent.

Kit now ties delivery authority to the assignment [1]. The main thread, a side chat, and a delegated agent can each carry an engineering task through its authorized endpoint. A request to prepare a pull request ends at the pull request. An assignment to land a change can include the merge after its checks and approvals pass. An assignment to ship to an existing environment can include running its approved deployment workflow.

Consider a stale heading in a README. The agent can compare the entire diff with the issue, check that only the heading changed, and record the exact reviewed commit and validation. That record gives the maintainer a concrete change to inspect. A change with an independent review requirement still goes to a separate reviewer. GitHub applies the repository's required approvals and checks in either case.

The same authority across contexts makes ownership more important. Two agents can take separate worktrees and complete separate pull requests. A shared branch or deployment action needs one owner so parallel work does not duplicate a write. The assignment also carries the target and any limits. A delegated agent can act within those limits using the access its host provides.

Kit's checks cover the contract delivered to a repository, the embedded rules, and recognition of prior PR templates during reconciliation. Those checks establish what guidance reaches an agent. A comparison across agent hosts would be needed to measure whether the new guidance produces fewer handoffs or catches a different set of mistakes.

## References

1. [Kit's scoped autonomy change](https://github.com/jamesonstone/kit/pull/336)
