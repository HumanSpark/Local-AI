# Coding agents (r6.14)

Fixing and changing real software on its own, checked by each project's tests.

**Against the frontier:** Level on everyday and medium fixes, but much slower; Claude solved all ten large changes, mine half. ([how it compares](../FRONTIER.md))

## Charts

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../assets/charts/coding-by-difficulty-dark.svg">
  <img src="../assets/charts/coding-by-difficulty-light.svg" alt="Chart: coding by difficulty" width="720">
</picture>

Data: [coding-by-difficulty.csv](../assets/charts/coding-by-difficulty.csv)

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../assets/charts/hard-bank-reply-limit-dark.svg">
  <img src="../assets/charts/hard-bank-reply-limit-light.svg" alt="Chart: hard bank reply limit" width="720">
</picture>

Data: [hard-bank-reply-limit.csv](../assets/charts/hard-bank-reply-limit.csv)

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../assets/charts/engine-speed-dark.svg">
  <img src="../assets/charts/engine-speed-light.svg" alt="Chart: engine speed" width="720">
</picture>

Data: [engine-speed.csv](../assets/charts/engine-speed.csv)

## What works best now

- **In production: Qwen3.8-Flash-Next** on Halogen (Halogen's own checkpoint, community template, effort low), since 2026-11-04.
  Why: Best local result on all three coding banks (15/15, 9/10, 5/10), passed the everyday-work tests at effort low in a third of the time, and runs fastest on Halogen.
- **Best alternative: Qwen3.8-27B** on Talus (Q4), since 2026-11-06.
  Why: 8/10 on the bigger-fixes bank and stronger than the July model on hard knowledge work; slower than production.
- **Best alternative: Ornith 1.5 35B** on llama.cpp (Q8_0), since 2026-11-07.
  Why: Tied production at 9/10 on the bigger-fixes bank at 30.4 minutes a task; 3/10 on the hard bank.
- **Best alternative: Qwen4-35B-A3B (Halogen ht4)** on Halogen (Halogen 0.22.0, default thinking (high)), since 2026-12-06.
  Why: Same results as stock Qwen4 task for task, 1.5 to 3.7 times faster; production still passes more larger changes.

## Also tried

| Setup | Engine | Where it stands | Why |
|---|---|---|---|
| Qwen3.8-Flash-Next (HTR Htr5Core v0.2.4) (MTP3, 131K context) | HTR backup engine | tried | The fallback engine for production's model: same model, community compression; 6/10 against production's 5/10 on the hard coding bank; slower. |
| Qwen3.8-Flash-Next (UD-Q4_K_XL) (Vulkan) | llama.cpp | tried | About a third of Halogen's writing speed on the same model. |
| Qwen4-35B-A3B (Q4_K_M) (Vulkan, default thinking) | llama.cpp | tried | Everyday work as well as production; trails it on larger changes and runs at about 48 tok/s. |
| Ling-3.2-air (Q3_K_M) (Vulkan) | llama.cpp | rejected | Writes 37% faster than production's model on llama.cpp but solved 0 of 10 hard coding changes. |
| Hy4-Flash (220B) (SQ-96) | Strata | rejected | Stable but about 24 tok/s; 3/10 on the hard bank with every task at its hour limit. |
| Qwen3-Coder-30B (Q4) | llama.cpp | retired | The earlier coding pick; solved 2 of the bigger fixes. |

## The experiments behind this, best results first

| Experiment | Date | Result | What happened | Evidence |
|---|---|---|---|---|
| A lighter reasoning setting for coding (E159) | 2026-11-13 | in production | Low effort kept 8/10 at about a third of the time; made the default. | [results/e159-results.md](../results/e159-results.md) |
| Ten bigger fixes (E156) | 2026-11-06 | in production | Production 9/10, the 27B 8/10, Sonnet and Opus 8/10 each. | [results/e156-results.md](../results/e156-results.md) |
| Fifteen real fixes from our own projects (E154) | 2026-11-05 | in production | Two local setups solved all 15, like Claude Sonnet, at about 15 times the time. | [results/e154-results.md](../results/e154-results.md) |
| The hard coding bank again, with a reply budget (E204) | 2026-12-07 | works, with caveats | With a 65,536-token reply budget production solves 9 of 10 hard multi-file changes (5 of 10 before, when Halogen's 8,192 default cut replies); Qwen4 on Halogen also 9; every cut reply failed (7 of 7). | [results/e204-results.md](../results/e204-results.md) |
| Qwen4 on Halogen, the same tests as stock Qwen4 (E203) | 2026-12-06 | works, with caveats | Same scores as stock Qwen4 (14/15 fixes, 7/10 larger changes on the same tasks, 24/24 documents, 99% tool use) at 1.5 to 3.7 times the speed; production still leads on larger changes, 9/10. | [results/e203-results.md](../results/e203-results.md) |
| Qwen4-35B-A3B on our box, two file sizes and two thinking levels (E198) | 2026-12-05 | works, with caveats | 15/15 everyday fixes at both sizes, 24/24 documents and perfect tool use; 7 to 8 of 10 large changes against production's 9, at about 48 tok/s on llama.cpp; not a production switch on this engine. | [results/e198-results.md](../results/e198-results.md) |
| Qwen4 on AMD Loom, and the abliterated Qwen4 (E199) | 2026-12-04 | works, with caveats | The abliterated Qwen4 keeps its coding (15/15) and documents (24/24) but is 37% slower per fix; Qwen4 on Loom codes 14/15 only 8% faster than llama.cpp, far from the hoped-for 25%. | [results/e199-results.md](../results/e199-results.md) |
| Open-weights models in the cloud: a cheaper backup, and what they can do now (E195) | 2026-12-03 | works, with caveats | Ten rented open models solved all 15 everyday fixes and Hunyuan 4 Flash all 10 large changes for $0.23, level with the frontier on coding; GPT-6.1 Sol still wins client drafting; MiMo V2.6 Flash is the best cheap all-rounder. | [results/e195-results.md](../results/e195-results.md) |
| Inkling-2-Mini Unbound v3 against stock Inkling (E187) | 2026-11-30 | works, with caveats | Thinks a third as much with equal or better results (tool use 94% vs 89%, memory updates 18 vs 15 of 20, coding 14 vs 15), finishes jobs about 3x sooner, but writes each token 23% slower; not a production switch. | [results/e187-results.md](../results/e187-results.md) |
| Inkling-2-Mini Unbound v3 on the harder coding bank (E188) | 2026-11-30 | works, with caveats | Solved 8 of 10 hard coding fixes, tying Claude Sonnet and Opus and one behind production (9), but took 5.6 h to production's 3.5: it writes far less yet each step takes about 3.5x longer; not a production switch. | [results/e188-results.md](../results/e188-results.md) |
| Unbound v3 on the harder coding bank with prefix caching on (E189) | 2026-11-30 | works, with caveats | One setting changed: with prefix caching on, the hard bank took 1.4 h instead of 5.6 (9 s a step against 40; production 3.5 h, 12 s), solving 7 of 10; the earlier slowness was our setting, not the model. | [results/e189-results.md](../results/e189-results.md) |
| Claude models on the ten large changes (E178) | 2026-11-25 | works, with caveats | Claude Sonnet 5.5, Opus 5.5 and Fable 5.2 each solved 10/10; production solves 5/10. | [results/e178-results.md](../results/e178-results.md) |
| Ten large changes, tests visible (E167) | 2026-11-18 | works, with caveats | GPT-6.1 Sol 10/10, production 5/10. | [results/e167-results.md](../results/e167-results.md) |
| Newer local coding models on the bigger fixes (E158) | 2026-11-07 | works, with caveats | Ornith 1.5 35B tied production at 9/10; nothing beat it. | [results/e158-results.md](../results/e158-results.md) |
| The local halves of the cloud-vs-local pairs: Gemma 4, Nemotron 3 Nano, Inkling-2-Mini (E196) | 2026-12-04 | a correction to our own test | Gemma 4 26B scored far better on our box than rented (documents 23 v 17, coding 11 v 6) because the host ran it without thinking; with thinking on the rented copy matches ours exactly. | [results/e196-results.md](../results/e196-results.md) |
| The newer HTR release, same model (E179) | 2026-11-25 | informational | No measurable speed change at one user (about 44 tokens a second both releases); 3 of 3 large changes still solved. | [results/e179-results.md](../results/e179-results.md) |
| Coding models a comparison widget recommended (E145) | 2026-09-25 | inconclusive | They tied with what we had already run. | [results/e145-results.md](../results/e145-results.md) |
| Four coding models on the same tasks (E143) | 2026-09-24 | inconclusive | They tied on passes and split the tasks in opposite ways. | [results/e143-results.md](../results/e143-results.md) |
| Tess-4.5 against Inkling-2-Mini, fuller test (E186) | 2026-11-29 | did not work | Tess was better at tool use (96% vs 89%) and memory updates (17 vs 15 of 20), Inkling faster and 15/15 vs 14/15 on coding; neither beats production. | [results/e186-results.md](../results/e186-results.md) |
| Ling-3.2-air on the box (E176) | 2026-11-24 | did not work | Writes 37% faster than production's model on llama.cpp, but solved 1 of 15 everyday fixes and 0 of 10 large changes; thinking off made it loop. | [results/e176-results.md](../results/e176-results.md) |
| Production's model on the HTR engine (E177) | 2026-11-24 | not adopted | 6/10 against Halogen's 5/10 on large changes, but slower; kept as a fallback. | [results/e177-results.md](../results/e177-results.md) |
| Hy4-Flash on the Strata engine (E171) | 2026-11-22 | did not work | Stable but slow; 3/10 with every task at its hour limit. | [results/e171-results.md](../results/e171-results.md) |
| The same ten changes, tests hidden (E168) | 2026-11-19 | did not work | Both local setups solved 1 of 10. | [results/e168-results.md](../results/e168-results.md) |

