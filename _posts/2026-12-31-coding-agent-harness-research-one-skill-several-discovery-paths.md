---
layout: post
title: "Coding-Agent Harness Research X: One Skill, Several Discovery Paths"
category: engineering
date: 2026-12-31 13:30:00 -0500
---

What should travel when a team takes a skill from one coding agent to another? The instructions alone are rarely enough. A release-review skill might use a checklist and a sample changelog. If each host gets its own copy, a correction to the checklist can reach one team member and miss another. A supposedly shared procedure has acquired two owners.

The Agent Skills standard [2] describes a bundle with a `SKILL.md` and optional files around it. Codex looks for repository skills under `.agents/skills` [3]. Claude Code documents a different project path, `.claude/skills`, and supports symlinked directories there [4]. A shared format makes the bundle portable. Discovery still depends on where the host looks.

Kit makes the discovery difference explicit [1]. A project can enable Agent Skills validation and author its bundles under `.agents/skills`. It can also name discovery roots in `.kit.yaml`. For example, a project that lists `.claude/skills` gets a relative directory symlink from `.claude/skills/review-release` to `../../.agents/skills/review-release`. The checklist and sample changelog remain in the same bundle. Without a configured destination, Kit creates zero discovery links.

A symlink trades synchronization for filesystem dependence. It only helps when a checkout preserves links and the host follows them. Kit checks the canonical bundle locally and reports occupied destinations. If the team changes its configuration, the old links remain until the team removes them. This preserves existing entries and makes removing a discovery path a separate repository change that reviewers can see. Each host still decides when it loads a skill and what the skill can do.

A shared bundle also needs an owner for updates. If a Kit change affects a command or workflow a skill documents, update the skill in the same pull request and point it to `kit guide` or the canonical repository guidance.

On macOS, Kit's tests read the same reference and asset through links in two configured roots. They also confirmed that forced reconciliation preserved occupied paths. The project check flagged host extensions as advisories and failed on invalid standard metadata. A Windows cross-build passed. Windows link creation remains unverified at runtime.

In an earlier isolated Claude Code 2.1.358 run, the skill appeared in the startup lists after the per-skill symlink was created and disappeared when the link was removed. The host could access a bundled reference and asset through the link before calling the model. The test had no signed-in model session, so it left model-driven reference following unverified.

## References

[1] [Kit Agent Skills change](https://github.com/jamesonstone/kit/pull/338)<br>
[2] [Agent Skills specification](https://agentskills.io/specification)<br>
[3] [Codex skill discovery](https://learn.chatgpt.com/docs/build-skills#where-codex-loads-local-skills)<br>
[4] [Claude Code skill discovery](https://code.claude.com/docs/en/skills#choose-where-skills-load)
