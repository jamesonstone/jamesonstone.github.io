---
layout: post
title: "The Bitter Lesson, One Level Down"
category: ai
date: 2026-12-02 16:05:00 -0500
---

In 2019, Rich Sutton read the biggest lesson out of seventy years of AI research and said it plainly: general methods that leverage computation are ultimately the most effective, and by a large margin [1]. Search and learning keep beating the structure people build from their own understanding of a problem. That structure helps in the short term, then plateaus and even inhibits further progress. It is one of those ideas that seems obvious only after someone sees it.

This post is a small homage to it. I want to look at one piece of it: the role decomposition might play. I can't see a clever algorithm that is cleverer than the parts it's built from, and those parts are inherently simple. At first, "break the problem into small, simple parts" could sound like the hand-built structure Sutton warns about.

My claim is that scaled methods win because they find the decomposition themselves. A neural network is not one clever algorithm. It is billions of trivially simple operations. Gradient descent is a simple local rule, applied over and over. So "simple parts compose into the clever thing" fits inside his lesson. It may be the mechanism underneath what he describes. What he warns against is people choosing the parts by hand, and he says so directly: we should build in only the meta-methods that can find and capture this complexity, and "the search for them should be by our methods, not by us" [1].

I already said a version of this about a [memory system](https://jamesonstone.io/blog/2026/11/14/memory-systems-a-rule-not-a-structure.html): the gain is in the iteration, not in a structure designed on top.

The weak spot is the word "simple." Some parts are simple only once you've already found the right cut. And some behavior only shows up in how the parts interact, so a complete list of simple parts does not hand you the whole. "Every problem decomposes this way" is too strong. The claim I can stand behind is narrower: every solution we can build is made of simple parts, and finding the right parts is the hard problem.

That is the same work I argued for in [Specificity Is the Solution](https://jamesonstone.io/blog/2026/11/24/specificity-is-the-solution.html). Generalization is what training rewards. The real work is finding the specific, load-bearing detail the median answer erases. Then, and only then, [generalize it](https://jamesonstone.io/blog/2026/11/25/do-things-that-dont-generalize-then-generalize-them.html). The cut comes first. The general method comes after.

Finding the parts is the hard problem.

---

[1] Rich Sutton, ["The Bitter Lesson"](http://www.incompleteideas.net/IncIdeas/BitterLesson.html), March 13, 2019
