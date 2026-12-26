---
layout: post
title: "Information Refineries, Not Mines"
category: ai
date: 2026-12-26 09:15:00 -0500
---

Tim DeHerrera recently described LLMs as "learned transducers operating as information refineries" [1], a line that caught my eye when Bryce Weiner shared it [2]. In his companion Lean 4 repository, DeHerrera sharpens the contrast: "information refineries, not mines" [3].

The claim rests on the Data Processing Inequality. A closed computation cannot originate new empirical bits about the world beyond what is already in its inputs, meaning its training data and prompt, without an external grounding channel such as sensors, experiments, or reality-coupled verifiers [3]. A mine pulls new ore out of the ground. A refinery separates, concentrates, and reshapes material that is already there.

There is a real pushback to taking that picture too literally. Deployed LLM and agent systems are rarely closed: compilers, test suites, proof checkers, tools, sensors, and human feedback all act as external grounding channels. The theorem itself also does not rule out discovering new proofs, code, or strategies already entailed by the inputs, a boundary DeHerrera's own repository notes explicitly [3]. And calling these systems "learned transducers" rather than artificial intelligence is a framing label, not a formal proof about what counts as AI.

Still, the refinery metaphor lands hard right now because of the surge in mathematical solution velocity. Papers, formal proofs, Lean 4 mechanizations (including DeHerrera's own repository), and automated validation are getting completed at a pace we have not seen before. In mathematics and formal verification, the premises are already in the input and the work is drawing out checked consequences. That is pure refinement.

Where I push the framing further is on blended findings. A model working in isolation may not originate a brand-new empirical fact out of thin air. Yet connecting ideas across separate domains is still somewhat nascent, and it is a real path to innovative discovery. When findings from different fields line up and produce a corroborated shift in perspective, that synthesis does not stay trapped inside the inputs. It changes what we know to look for, what we test, and what new empirical findings come next. Refining across boundaries can still lead to the mine.

---

[1] Tim DeHerrera (`@nrdqed`), X post, December 25, 2026. https://x.com/nrdqed/status/2136273844507906088<br>
[2] Bryce Weiner (`@BryceWeiner`), X quote-post, December 25, 2026. https://x.com/BryceWeiner/status/2136276861797978370<br>
[3] Tim DeHerrera (`nrdxp`), *Grounding Necessity* (Lean 4 formalization and whitepaper), GitHub repository. https://github.com/nrdxp/grounding-necessity
