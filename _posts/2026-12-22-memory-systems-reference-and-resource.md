---
layout: post
title: "Memory Systems XXXVIII: Reference and Resource"
category: ai
date: 2026-12-22 10:00:00 -0500
---

"Thinking With Images" lets a vision-language model point at a region of an image, crop it, and reason over the zoomed-in view. A new paper, "Demystifying Thinking With Images," finds something narrower. The authors call it "a learned resolution gap-filling strategy rather than a general reasoning scaffold" [1].

On nine general benchmarks, answering in a single pass is 1.38% more accurate on average than the full pipeline. Where the pipeline does help, on high-resolution images, grounding alone keeps most of the gain, and replacing the crop with an unrelated or black image barely changes accuracy. The models zoom in anyway: 61% to 74% of the questions they grounded on were already answered correctly without it.

What I want to take from the paper is the method itself, moved out of the model and into external storage, as a reference and resource method for Nightingale. The paper splits the habit into three steps: pick a region, cut it out, and reason over the cut-out.

Picking the region becomes Serve choosing a reference. The reference names an Operation, the part of its stored source that matters, and the Thread that says why it belongs now. Cutting it out becomes resolving that reference against external storage and returning only that slice, the resource. Reasoning over it stays with the working model.

The design changes below are proposals.

A reference can be the whole answer. Pointing kept most of the gain, so Serve may return the reference alone. Naming the Operation and why it belongs is often enough.

The resource gets resolved only when what's already in front of the agent lacks detail the current Narrative needs.

Left to habit, most resolutions would be wasted. Whether to resolve is Serve's decision, and it's recorded as Evidence, so a resolution that went unused is visible afterward. Paired scenes, the same Operation once where the Narrative needs its source and once where it doesn't, can feed Dream's proposals about when to resolve.

A reference is justified only by a Thread in the current Narrative, never by similarity alone. [Withholding](/blog/2026/11/08/memory-systems-withholding.html) says Serve is withholding, not retrieval, so a reference is a pointer Serve chose, not a search result. Reference and resource describe the shape of what Serve returns, and the verbs stay Serve, Propose, Reconcile, and Dream. Serve decides whether the slice comes with the reference. A reference also carries the Operation's version and state, so a pointer to a retired or superseded Operation, or to an expired source, shows up as a stale Serve.

Someone could object that splitting a lookup into a reference and a resource adds a step without adding anything. My read is that the decision is the point. The act of pointing carried most of the gain, and the extra detail was usually unneeded.

Where I land is that memory can hand over a pointer without handing over the thing it points to. The reference says what belongs and why. The resource comes along only when the scene is missing the detail it holds.

---

[1] Bingyang Wang, Xinyan Velocity Yu, Yunjie Tian, Haozheng Luo, Di Fu, Nuno Vasconcelos, and Yijiang Li, "Demystifying Thinking With Images," arXiv:2612.12272, December 2026. https://arxiv.org/abs/2612.12272

*[A philosophical exploration in memory systems](/blog/2026/11/08/memory-systems-introduction.html), part 38.* [Terms](/blog/2026/11/08/memory-systems-terms.html) · [Previous: Don't Eat the Menu](/blog/2026/12/21/memory-systems-dont-eat-the-menu.html) · [Next: One of the Threads](/blog/2026/12/25/memory-systems-one-of-the-threads.html)
