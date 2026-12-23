---
layout: post
title: "The Hammer in the Hand of a Master Builder"
category: ai
date: 2026-12-23 09:30:00 -0500
---

Put a hammer in my hand and put the same hammer in the hand of a master builder. Same steel, same handle, different tool. I see a blunt object for driving nails. The builder reads the grain, feels when a board is about to split, and knows when to set the hammer down and reach for something else, as I wrote in [A Screw, Not a Nail](/blog/2026/12/16/a-screw-not-a-nail.html).

That is why the chorus that "coding is dead" or "coding is solved" feels premature. To borrow Mark Twain's line, the reports of coding's death have been greatly exaggerated [1]. Plain-English agents changed who can swing the tool. They did not flatten the difference between swinging it and knowing what you are building.

In [The Same Word, Twice](/blog/2026/12/19/the-same-word-twice.html), I argued that expert language overlays regular language. Knowing the expert layer means knowing what a word rules out, what it depends on, and what breaks when you use it loosely.

A live stream this month made that gap easy to see. The streamer Félix "xQc" Lengyel spent days building a game on Twitch with Claude and Codex, pitching the experiment as "Zero knowledge, Zero lines of code" [2]. In one clip that made the rounds, he told his agents, "Whatever the fuck git is. Do the git thing. I don't know what it is, but just do that" [3]. Between commands, he kept sending swarms of subagents at the project to brute-force his way forward [3].

The remarkable part is that it worked, up to a point. He got a playable game moving on screen, with tens of thousands of viewers watching and engineers from OpenAI and SpaceXAI dropping in to coach him [3]. The agent filled in the mechanics of git so he didn't have to.

That is also where the limit shows up. Asking for "the git thing" delegates the keystrokes, not the judgment. When a branch goes sideways, a swarm steps on its own edits, or a working demo hides a structural mess, the prompt that got you there cannot tell you what broke. There is a quality to understanding, and it has to live somewhere outside the tool. Checking whether the model solved [the right task](/blog/2026/11/24/the-right-task.html) requires knowing enough of the domain to recognize when the output is quietly wrong.

The fair pushback is that xQc still built something playable on stream without knowing what git does, which suggests the understanding might not need to sit with the operator at all. Maybe the tool can hold it for both of us.

My read is that a demo hides the bill. An agent can execute "the git thing" and spin up a hundred subagents, but someone still has to know what good looks like, what to ask for next, and when to throw a branch away. Handing the hammer to a novice produces a lot of driven nails. It does not produce a sound frame.

Which leaves the harder question: why can't the coding agent itself be the place that understanding lives? That is where I'm headed next.

---

[1] Twain's earliest published wording appeared in the *New York Journal* on June 2, 1897: "The report of my death was an exaggeration." See Quote Investigator, ["Quote Origin: Reports of My Death Are Greatly Exaggerated"](https://quoteinvestigator.com/2024/06/07/report-death/), June 7, 2024.<br>
[2] Félix Lengyel (@xQc), [post on X](https://x.com/xQc/status/2131734152277905910), December 12, 2026.<br>
[3] Clip posted by @gabexeet on [X](https://x.com/gabexeet/status/2131604208357106116), December 11, 2026; Liam Wright, ["OpenAI's Codex chief shows xQc how to put up to 128 AI agents to work on his game"](https://cryptoslate.com/openais-codex-chief-shows-xqc-how-to-put-up-to-128-ai-agents-to-work-on-his-game/), CryptoSlate, December 14, 2026.
