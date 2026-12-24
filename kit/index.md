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
