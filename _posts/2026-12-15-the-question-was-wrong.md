---
layout: post
title: "The Question Was Wrong"
category: engineering
date: 2026-12-15 08:00:00 -0500
---

A while back I did an interview where the first part was a system design question: design an architecture "using agents" for a real-time system. The setting was trust and safety for a rideshare-style company, meaning how to handle safety events while a drive is in progress.

My answer was "don't do that."

I knew right away I wasn't going to get the job. The question was wrong, and my answer only pointed that out.

It has bothered me since, because the premise is unrealistic. Think about what a during-the-drive safety event is. Something is happening right now, to a real person in a moving car, and the system has to notice, decide, and act fast, the same way every time. What do you need an "agent" to do in that loop? If it's anywhere near real time, you don't, because you can't. You'll spend more time trying to shoehorn an agent in than getting the results you need.

What scares me is less the question than who was asking it. This is a company with real size and weight behind its systems, and the question took the agents for granted. Nobody seemed to have stopped to ask whether the premise was right. When an organization that big starts from the tool and works backward to the problem, the problem is what gets shortchanged.

Of course technology will improve. And of course there are some things you can do with JEV [1] and with System 1 [2]. But right now, for a system that has to act during the drive, LLMs are the wrong tool.

So my answer stands: don't do that.

---

[1] Diogo Almeida, "I Love You So Jev Much," AI Engineer CODE 2026, November 11, 2026. https://ai.engineer/talks/Cyt3LU8TyNc-i-love-you-so-jevving-much<br>
[2] Daniel Kahneman, *Thinking, Fast and Slow*, Farrar, Straus and Giroux, 2011.
