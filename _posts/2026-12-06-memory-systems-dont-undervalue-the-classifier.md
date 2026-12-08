---
layout: post
title: "Memory Systems XXXII: Don't Undervalue the Classifier"
category: ai
date: 2026-12-06 11:00:00 -0500
---

When you see a lamp, you know it's a lamp. You don't need to recall the one in your grandmother's living room, or the one on your desk, to know what to do with this one. You know roughly what a lamp looks like and what it does, and that's enough to turn it on.

That's the part of memory I think gets undervalued in the systems being built for language models: the classifier, the process that looks at a thing and works out what kind of thing it is.

Heidegger argued that we don't first meet the world as objects with properties. We meet it as equipment, things that are for something, ready-to-hand [1]. A hammer shows up as something for hammering before it shows up as wood and steel. My read is that memory works the same way. What you keep about lamps isn't a record of every lamp. It's what makes something a lamp, so that anything that looks like a lamp and does lamp things can be used as one.

Psychology has names close to this. Endel Tulving separated episodic memory, the specific occurrence, from semantic memory, general knowledge about the world [2]. Eleanor Rosch showed that people organize categories around prototypes, the typical member, rather than a list of every member [3]. Neither says memory is a tool. Both say people don't run on instances alone.

The mistake I think might be happening, and I say it humbly, is that LLM memory systems mostly store instances: the exact turn, the exact fact, the exact occurrence of the exact thing. Then they retrieve or recommend from that pile. The pile grows with every encounter, and the next lamp is only useful if it happens to sit close to one already stored.

The other way is to run a process on whatever comes in before it's stored. Classify it. Pull out the attributes that make it the kind of thing it is. Store that abstract version, so it can be recalled for anything in the same category and used the same way. The instance can stay around as evidence. The memory is the category.

That puts the classifier on the write path. It also makes memory less a retrieval or recommendation system and more a tool: something you reach for to act, not something you search.

Abstraction does lose things. Sometimes the specific lamp matters, like the one with the loose switch. A good classifier has to notice when the instance is the point and keep it. But the default should run the other way. Remember what a lamp is, not every lamp you've seen.

---

[1] Martin Heidegger, *Being and Time* (1927), §15<br>
[2] Endel Tulving, "Episodic and Semantic Memory," in *Organization of Memory*, ed. E. Tulving and W. Donaldson (Academic Press, 1972)<br>
[3] Eleanor Rosch, "Cognitive Representations of Semantic Categories," *Journal of Experimental Psychology: General* 104, no. 3 (1975)

*[A philosophical exploration in memory systems](/blog/2026/11/08/memory-systems-introduction.html), part 32.* [Terms](/blog/2026/11/08/memory-systems-terms.html) · [Previous: Hooks Do Not Share a Lifecycle](/blog/2026/12/06/memory-systems-hooks-do-not-share-a-lifecycle.html) · [Next: Polyglot Sidecars, One Dataplane](/blog/2026/12/07/memory-systems-polyglot-sidecars-one-dataplane.html)
