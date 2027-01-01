---
layout: post
title: "Coding-Agent Harness Research XI: The Harness Outside the Commit"
category: engineering
date: 2027-01-01 11:18:00 -0500
---

What should go into a pull request when an agent needs a spec, a workflow, and a set of rules to make one product change? A repository can carry all three. That gives another checkout the same starting point and lets reviewers see changes to the harness. When the repository already has its own engineering policy, though, adopting a second set of setup files can become a change to negotiate before the product work starts.

Kit [1] treats this as a storage choice. Its normal setup keeps project guidance in the repository. An explicit opt-in instead keeps Kit artifacts out of commits. Checkout-local storage keeps shared guidance and the application card in the primary checkout, with a working spec beside the source in each linked worktree. External storage keeps those artifacts outside the checkout. Both use the same contract, contextual rules, and spec format. The application card follows the selected storage location, with the same evidence fields it would have in a tracked README.

Consider an agent working on a change while a second branch has its own spec. The branches share a repository identity, but each needs a separate working copy of its plan. Before merging, run `kit archive snapshot` with the pull request number to capture the spec for the current PR head. After GitHub confirms the merge, run `kit archive finalize` to preserve that snapshot. In a fresh worktree on the same machine, `kit archive read` retrieves it by pull request number or full merge commit. The code change enters project history, and the record of why it happened remains readable on that machine.

Moving the harness changes what a fresh checkout can reproduce on its own. A teammate or hosted runner still needs an approved source for any inputs that its checks require. On GitHub Enterprise Cloud, organization rulesets can require workflows from a central repository when the organization and workflow permissions allow it [2]. Local evidence cannot stand in for a required hosted result.

Two private GitHub pilots took synthetic changes through real pull requests and squash merges, one per storage mode. Linked worktrees read the same project card and kept their numbered specs separate. The staged changes, pull request diffs, and merged trees contained only the synthetic product and test files. From fresh worktrees on the same machine, lookups by pull request and merge commit returned the original spec bytes.

An ordinary init dry run in an unrelated checkout matched Kit v3.0.78 byte for byte, even with another project opted in. Explicit Codex sessions read the profile guidance in both modes. Automatic host discovery remains untested. The pilot repositories had zero hosted checks, and parity with an organization’s hosted CI remains unverified.

## References

[1] [Kit implementation](https://github.com/jamesonstone/kit/pull/340)<br>
[2] [GitHub organization ruleset workflows](https://docs.github.com/en/enterprise-cloud%40latest/repositories/configuring-branches-and-merges-in-your-repository/managing-rulesets/available-rules-for-rulesets#require-workflows-to-pass-before-merging)
