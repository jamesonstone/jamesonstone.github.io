---
layout: post
title: "Don't Sweat the Technique"
category: ai
date: 2027-01-01 10:05:00 -0500
---

Discounting any method, strategy, function, or idea in the agentic era is a bad idea. I know because I've done it twice.

The first was [Skills](https://agentskills.io/specification). My concern was that they load up the context window unnecessarily. Every instruction you add is something the model has to carry, whether the task needs it or not. The second was [MCP](https://modelcontextprotocol.io/specification/latest). It was underperformant compared to an organized CLI, or an API with good instructions. Why route a model through a protocol layer when it can already read docs and run commands?

I think I was right on both counts, at the time. What I discounted was that the methods themselves would progress.

Skills were built to load only a name and a short description up front, roughly a hundred tokens each, and to pull in the full instructions only when a task calls for them [1]. MCP got tool search, which keeps tool definitions out of context until the agent looks for them. Anthropic measured an 85% reduction in token usage in its own example [2]. It also got code execution, where the agent writes code against MCP servers instead of calling every tool directly, which took one workflow from 150,000 tokens to 2,000 [3]. In other words, MCP moved toward the thing I preferred: code, and instructions read on demand.

Neither one replaced the other approaches. Both continue to develop, and both have their place.

That's the part my skepticism missed. I judged each method by its current performance and treated that as its ceiling. In this era, the current performance of anything is a snapshot. The method, the model, and the harness around it are all moving at once. I argued in [Micromanaging the Model](/blog/2026/11/15/micromanaging-the-model.html) that a Skill has to keep earning its place with every release. The same test applies to my opinions about Skills.

You could argue that skepticism is what keeps you from chasing every new thing. You can't adopt everything, and most new approaches won't survive. That's fair. Skepticism about how something performs today is useful. Prejudice is deciding what it will always be.

So I keep my verdicts provisional. A method I wrote off last quarter gets another look this quarter. As I wrote in [No Sacred Cows in AI](/blog/2026/10/17/no-sacred-cows-in-ai.html), canonizing whatever works today is a trap. Writing off whatever doesn't is the same trap, pointed the other way. Any prejudice in approach to new technology is a dumb one, and I've had two of them.

---

[1] Anthropic, "Equipping agents for the real world with Agent Skills," October 16, 2025. https://www.anthropic.com/research/equipping-agents-for-the-real-world-with-agent-skills<br>
[2] Anthropic, "Introducing advanced tool use on the Claude Developer Platform," November 24, 2025. https://www.anthropic.com/engineering/advanced-tool-use<br>
[3] Anthropic, "Code execution with MCP: Building more efficient agents," November 4, 2025. https://www.anthropic.com/engineering/code-execution-with-mcp
