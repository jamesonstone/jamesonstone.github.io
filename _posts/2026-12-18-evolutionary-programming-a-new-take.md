---
layout: post
title: "Evolutionary Programming: A New Take"
category: engineering
date: 2026-12-18 08:00:00 -0500
---

Imagine starting a project with zero requirements, or with bad ones. The usual answer is to go gather them: interviews, tickets, a spec nobody reads twice. I recently tried something different, and it's a new type of programming for me.

I wrote an SOP, a standard operating procedure in the ordinary sense: the steps you follow to do the job. I had a coding agent implement it. Then I refined the SOP. Then I put the agent on a cron, running over the SOP again and again. Each run shows me where the procedure is vague, wrong, or missing a step, and I fix the document, not the code.

After enough loops, I had my requirements, and I never gathered any of them. They came from watching the procedure run and correcting it until it stopped surprising me.

Then I used the same scheduled agent to build a classical compute application behind it, step by step. Every part of the SOP that produces something tangible becomes a component. The architecture ends up perfectly modular, because it's built only on the artifacts the SOP actually produces. Nothing in the system exists because someone guessed it might be needed.

Then the SOP evolves too. As each component lands, the procedure is rewritten to use it, and a step the agent used to reason through becomes a call to code that just does it. Over time, the scheduled LLM task outsources itself to the classical systems it helped build. What's left for the model is the part that still needs judgment.

The difference is efficiency over time. The system works almost immediately, on day one, because an agent following a procedure is already doing the job. Then efficiency gets built into the process one component at a time. Work that used to run one step after another inside a single agent loop can run in parallel once it lives in code.

The loop doesn't stop when the application exists. The agent keeps running the SOP on its cron, so the requirements keep refining, and the software follows the procedure instead of the other way around.

I've been calling this evolutionary programming, though the name is taken. Lawrence Fogel used it in the 1960s for algorithms that evolve solutions through mutation and selection [1]. What I'm describing is closer to Gall's Law: "A complex system that works is invariably found to have evolved from a simple system that worked" [2]. The SOP is the simple system that works, and the application is what it evolves into.

You could say this just moves requirements gathering into the SOP, and someone still has to write a good one. Partly true. But writing a procedure and watching it run is a different activity from asking people what they want. People are bad at describing requirements in the abstract and good at spotting what's wrong with a concrete run, and the cron hands you a concrete run every time it fires.

---

[1] Lawrence J. Fogel, Alvin J. Owens, and Michael J. Walsh, *Artificial Intelligence through Simulated Evolution*, Wiley, 1966.<br>
[2] John Gall, *Systemantics: How Systems Work and Especially How They Fail*, 1975.
