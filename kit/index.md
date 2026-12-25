---
layout: default
title: Kit
description: Set up, validate, and maintain repository-local guidance and project memory for coding agents.
permalink: /kit/
project_page: true
---

<header class="section-masthead product-hero" markdown="block">
<div markdown="block">
<p class="product-kicker">Open-source command-line tool</p>

# Kit

<p class="product-lead">Keep agent guidance with the code.</p>

Give coding agents a shared set of project rules and a place to record decisions. Kit sets up that guidance, checks it, and helps you keep it current.

<div class="product-actions" markdown="block">
[Download Kit](https://github.com/jamesonstone/kit/releases/latest)
[View source on GitHub](https://github.com/jamesonstone/kit)
</div>
</div>

<figure class="product-sample" markdown="block">
<figcaption>Commands to keep handy</figcaption>

~~~
kit guide
kit health
kit check --project
~~~

</figure>
</header>

<section class="product-section" aria-labelledby="how-kit-works" markdown="block">

## How Kit works

<div class="product-options" markdown="block">
<div markdown="block">

### Repository guidance

Kit puts the same contract into the instruction files for coding agents. It also installs rules for specific tasks, such as preparing a pull request or validating a deployment.

</div>
<div markdown="block">

### Project memory

Keep project-wide rules in a constitution, feature decisions in specs, and testing commands in a reusable reference. Run `kit check --project` to validate the project setup.

</div>
</div>

</section>

<section class="product-section" id="install" aria-labelledby="install-kit" markdown="block">

## Install Kit

Choose a build for macOS, Linux, or Windows from the [latest release](https://github.com/jamesonstone/kit/releases/latest). If you use Go, run:

~~~sh
go install github.com/jamesonstone/kit/v3/cmd/kit@latest
~~~

From your project root, run `kit init --dry-run` to preview the files Kit would add. Run `kit init` when you’re ready to apply them. For a repository that already uses Kit, use `kit reconcile --dry-run --diff` to preview updates.

[Read the commands guide](https://github.com/jamesonstone/kit/blob/main/docs/commands.md) · [Explore the project files](https://github.com/jamesonstone/kit/blob/main/docs/overview.md)

</section>

<section class="product-section product-essay" aria-labelledby="why-kit-exists" markdown="block">

## Why Kit exists

A repository can tell you when a setting changed. Finding out why is harder. Imagine asking an agent to raise a worker’s concurrency. It can find the setting and run a benchmark. It may have no way to learn that the downstream service applies one rate limit across all workers.

If that decision lives in a closed chat, every new session has to rediscover it. The Git history shows the number. A short spec can explain the limit and say which measurement would justify changing it.

### Keep decisions close to the work

Different facts have different lifetimes. A project-wide rule belongs in the constitution. The reason for a particular change belongs in its feature spec. A repeatable way to validate the project belongs in the testing reference. Keeping each fact in a predictable place makes it easier for the next person or agent to find it, question it, and update it when the evidence changes.

That division also helps when you change tools. Kit writes the same core contract into the instruction files used by different agents. A new session can pick up the repository’s rules and decisions without relying on the previous session’s transcript. The agent still has to inspect the current code and decide how to do the work.

### Make rules earn their place

A rule pays for itself when it supplies something the agent would otherwise have to guess. Precise review and publication requirements are useful when shipping a change. A task-specific procedure can stay in a contextual rule until the work calls for it. Kit retired its [Work Ledger requirement](/blog/2026/12/05/coding-agent-harness-research-retiring-an-agent-rule.html) after it added bookkeeping and gave people little they could act on.

Use code where a check can return a definite result. `kit check --project` can verify the repository’s guidance structure and configured source-file limits. Judging whether the worker can safely run faster still calls for relevant measurements and a decision about how much risk is acceptable. Kit’s job is to give that decision a record the next session can use.

Read [What the Repo Knows](/blog/2026/11/22/coding-agent-harness-research-what-the-repo-knows.html) for the question behind the harness and [Building Code and Recipes](/blog/2026/12/04/building-code-and-recipes-kit-beside-freehand.html) for the distinction between project boundaries and working habits.

</section>
