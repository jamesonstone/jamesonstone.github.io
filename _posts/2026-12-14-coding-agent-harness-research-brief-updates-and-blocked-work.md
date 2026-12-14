---
layout: post
title: "Coding-Agent Harness Research VI: Brief Updates and Blocked Work"
category: engineering
date: 2026-12-14 10:20:00 -0500
---

A project can require a rigorous completion report and still waste the reader's attention by asking for the same treatment of a one-line status reply. OpenAI's GPT-6.3 prompting guide suggests trying the removal of broad style instructions one at a time while keeping the formats the project needs [1]. That prompted a review of two places where Kit gives agents a default but leaves the boundary implicit [2].

Kit's writing rule now gives short status replies and routine progress updates room to use concise plain prose. A significant finding, a change of direction, or a blocker warrants an update. When the user or host has set a cadence, that cadence applies. Plans, review findings, and completion reports still use the existing Simplified Technical English default. Evidence and required output formats still apply to a brief reply.

The other change concerns completion. Suppose an audit portal is offline and the requester needs a signed report. The agent can still deliver the verified rollup from an independent log and explain why the signed report is unavailable.

Asking for approval can leave a usable substitute waiting while the requester is away. A team that can accept an unsigned export can authorize that fallback when it assigns the task. If the signature is part of acceptance, the agent can deliver the verified results immediately and hold the unsigned export until the requester approves the substitution.

The initial samples showed how much of this an agent may do already. In fresh sessions on synthetic cases without tools, both the original and revised instructions produced a one-line status, skipped an unchanged wait, and returned the partial handoff with its blocker. A separate pair presented a blocked signed PDF and an available unsigned alternative. Both agents delivered the verified results from the independent log. The agent with the revised wording also asked for approval to provide the unsigned file.

The single pair shows how an instruction can make a decision visible to the requester. It establishes no frequency or reliability claim. Kit's testing reference now records the comparison procedure so later changes can repeat it with different tasks and hosts.

---

[1] [OpenAI, GPT-6.3 prompting best practices](https://developers.openai.com/api/docs/guides/latest-model?model=gpt-6.3-astra#prompting-best-practices)<br>
[2] [Kit PR #324](https://github.com/jamesonstone/kit/pull/324), implementation and validation
