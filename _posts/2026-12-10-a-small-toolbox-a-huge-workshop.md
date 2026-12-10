---
layout: post
title: "A Small Toolbox, a Huge Workshop"
category: ai
date: 2026-12-10 11:50:00 -0500
---

Nanbeige4.3-3B arrived this week as an open model under Apache 2.0, and "3B" is doing a lot of work in that name [1]. It counts only the non-embedding parameters. The full model is about 4.17B, because a 166,144-token vocabulary with separate input and output embeddings adds roughly another billion. Hugging Face lists it as 4B.

It's also a looped transformer. The same 22 layers run twice for every token, so 3B of stored weights does roughly the compute of a 6B model [1].

Think of a craftsman who carries a small toolbox but rents a huge workshop. The tools are cheap to ship, but the bench space and the time spent going over each piece twice are where the real cost shows up. So the intelligence-to-stored-size ratio really is striking. The intelligence-to-compute and intelligence-to-memory ratios are much less so, and for running it locally, those are the ones that matter.

The bench space is the KV cache. Each loop keeps its own cache, and every layer uses full attention, so the model carries 44 layers' worth, about 169 KB per token [2]. One user ran it against Qwen4-35B-A3B on two RTX 4090s at 128K context. Nanbeige4.3-3B held 2.79 GB of weights and peaked at 30.9 GB of VRAM, decoding at 27.7 tokens per second. Qwen4-35B-A3B, with 56.4B parameters, held 35.18 GB of weights, peaked at 26.5 GB, and decoded at 118.3 [2]. The "3B" model used more memory, ran about four times slower, and ran out of memory on a single 4090. Nanbeige replied that this will be its last model built entirely on full attention, and that 4.4 and 4.5 will address it [2].

The quality claims hold up, within limits. Artificial Analysis scored it 15 on its Intelligence Index, the highest of any open-weight model under 20B total parameters. But Qwen4-35B-A3B, which uses about 3B active parameters per token, scores 25 [3]. Most of the headline benchmark table comes from Nanbeige itself, measured against models it chose [1].

This is [the tyranny of the KV cache](/blog/2026/11/26/the-tyranny-of-the-kv-cache.html) showing up in a model's design. Looping trades parameters for depth, and the bill arrives as cache.

---

[1] Nanbeige, [Nanbeige4.3-3B model card](https://huggingface.co/Nanbeige/Nanbeige4.3-3B)<br>
[2] yanhu546, ["Why does a 3B model need more VRAM at 128K than Qwen4 35B?"](https://huggingface.co/Nanbeige/Nanbeige4.3-3B/discussions/3), Hugging Face discussion, with Nanbeige's reply<br>
[3] Artificial Analysis, ["Nanbeige4.3-3B is the highest scoring open weights model under 20B total parameters"](https://artificialanalysis.ai/articles/nanbeige4-3-3b-is-the-highest-scoring-open-weights-model-under-20b-total-parameters), Dec 9, 2026
