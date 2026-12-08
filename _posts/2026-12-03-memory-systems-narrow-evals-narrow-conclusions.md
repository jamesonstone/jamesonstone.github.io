---
layout: post
title: "Memory Systems XXVII: Narrow Evals, Narrow Conclusions"
category: ai
date: 2026-12-03 14:50:00 -0500
---

Arjun Kumar's essay on agent memory [1] kept showing up in my X feed, and after thinking on it more I had some additional thoughts. I already wrote about the essay in [Search Is Not Serve](/blog/2026/12/02/memory-systems-search-is-not-serve.html).

My read is that their evals were too narrow to begin with, and therefore their conclusion is also narrow. The question I want to stay with here is the test.

The mistake, as I see it, is in the evals: in how the question was asked, and in how it was scored. Those benchmarks ask whether the agent can find a past answer. The dreaming they tested was summary compression feeding that retrieval. A dream of that kind could only help by making things easier to find. So when the model is strong enough to search the log itself, the dreamed wiki has little left to add. For that kind of dream, the result makes sense to me.

A score built that way cannot see a different job. It does not ask what a memory chooses to put in front of the agent for what it's doing now, or what it forgets. It also does not score Dream in the sense I use in this series: an offline pass that proposes changes to the [Narrative](/blog/2026/11/08/memory-systems-terms.html), and to which Operations stay live. Those proposals become durable only through Reconcile. That kind of Dream would show up as less garbage Served, and better withholding, not as higher recall.

So "dreaming isn't helpful" seems to go further than the question that was asked. A conclusion is only as wide as the question the eval asked.

I think that is a larger problem than one essay, in science and in the evals we use for agents. I'm not outside it. I build tests around the thing I already want memory to do, and a test built that way can make my own view look settled. I'd like more time with this than a post allows.

The strongest objection I can see is that if the job is to answer a later question, retrieval is the right score. I agree it is the right score for that job. My claim is only that it is not a judgment about memory as a whole.

---

[1] Arjun Kumar, ["The bitter lesson for agent memory"](https://hatchery.build/blog/the-bitter-lesson-for-agent-memory), Hatchery, Dec 2, 2026

*[A philosophical exploration in memory systems](/blog/2026/11/08/memory-systems-introduction.html), part 27.* [Terms](/blog/2026/11/08/memory-systems-terms.html) · [Previous: The Mesh Metaphor](/blog/2026/12/03/memory-systems-the-mesh-metaphor.html) · [Next: Fail-Open Memory](/blog/2026/12/04/memory-systems-fail-open-memory.html)
