# Office tools (r6.15)

Calling office tools: create a document, send an email, look up a client.

**Against the frontier:** Not compared yet. ([how it compares](../FRONTIER.md))

## What works best now

- **In production: Qwen3.8-Flash-Next** on Halogen (Halogen's own checkpoint, community template, effort low), since 2026-11-04.
  Why: Best local result on all three coding banks (15/15, 9/10, 5/10), passed the everyday-work tests at effort low in a third of the time, and runs fastest on Halogen.
- **Best alternative: Qwen4-35B-A3B (Halogen ht4)** on Halogen (Halogen 0.22.0, default thinking (high)), since 2026-12-06.
  Why: Same results as stock Qwen4 task for task, 1.5 to 3.7 times faster; production still passes more larger changes.

## Also tried

| Setup | Engine | Where it stands | Why |
|---|---|---|---|
| Qwen4-35B-A3B (Q4_K_M) (Vulkan, default thinking) | llama.cpp | tried | Everyday work as well as production; trails it on larger changes and runs at about 48 tok/s. |
| Qwen3-30B-A3B (Q4_K_M, Vulkan) | llama.cpp | retired | The July everyday model; replaced by Flash-Next. |

## The experiments behind this, best results first

| Experiment | Date | Result | What happened | Evidence |
|---|---|---|---|---|
| The lighter setting across eight kinds of everyday work (E160) | 2026-11-13 | in production | Matched maximum thinking on seven of eight at 0.41 times the time. | [results/e160-results.md](../results/e160-results.md) |
| Qwen4 on Halogen, the same tests as stock Qwen4 (E203) | 2026-12-06 | works, with caveats | Same scores as stock Qwen4 (14/15 fixes, 7/10 larger changes on the same tasks, 24/24 documents, 99% tool use) at 1.5 to 3.7 times the speed; production still leads on larger changes, 9/10. | [results/e203-results.md](../results/e203-results.md) |
| Qwen4-35B-A3B on our box, two file sizes and two thinking levels (E198) | 2026-12-05 | works, with caveats | 15/15 everyday fixes at both sizes, 24/24 documents and perfect tool use; 7 to 8 of 10 large changes against production's 9, at about 48 tok/s on llama.cpp; not a production switch on this engine. | [results/e198-results.md](../results/e198-results.md) |
| Qwen4 on AMD Loom, and the abliterated Qwen4 (E199) | 2026-12-04 | works, with caveats | The abliterated Qwen4 keeps its coding (15/15) and documents (24/24) but is 37% slower per fix; Qwen4 on Loom codes 14/15 only 8% faster than llama.cpp, far from the hoped-for 25%. | [results/e199-results.md](../results/e199-results.md) |
| Open-weights models in the cloud: a cheaper backup, and what they can do now (E195) | 2026-12-03 | works, with caveats | Ten rented open models solved all 15 everyday fixes and Hunyuan 4 Flash all 10 large changes for $0.23, level with the frontier on coding; GPT-6.1 Sol still wins client drafting; MiMo V2.6 Flash is the best cheap all-rounder. | [results/e195-results.md](../results/e195-results.md) |
| CIRU Halo v1.7.1 with 16-bit KV cache on stock Inkling (E192) | 2026-12-01 | works, with caveats | With its 8-bit memory switched off, v1.7.1 matches v1.6.0: memory updates 15 of 20, tool use 0.889, speed within 1%; the 8-bit memory is the only change that matters. | [results/e192-results.md](../results/e192-results.md) |
| CIRU Halo v1.7.1 with 8-bit KV and the DFlash 2 drafter (E193) | 2026-12-01 | works, with caveats | The maker's tested pairing works: short answers 25% faster (90 vs 72 tok/s), 32K decode 10% slower (48 vs 53), memory 16 of 20 and tool use 0.898, with 41% less KV memory; not a production switch. | [results/e193-results.md](../results/e193-results.md) |
| Inkling-2-Mini Unbound v3 against stock Inkling (E187) | 2026-11-30 | works, with caveats | Thinks a third as much with equal or better results (tool use 94% vs 89%, memory updates 18 vs 15 of 20, coding 14 vs 15), finishes jobs about 3x sooner, but writes each token 23% slower; not a production switch. | [results/e187-results.md](../results/e187-results.md) |
| Qwen4 Max on client drafting (E164) | 2026-11-17 | works, with caveats | Beat production on drafting but trailed both frontier references. | [results/e164-results.md](../results/e164-results.md) |
| Office tool use (create a document, send an email, look up a client) (E33A) | 2026-07-14 | works, with caveats | The July model called the right tool 91% of the time; judgement inside a call needed a human check. | [results/tool-use/E33-results.md](../results/tool-use/E33-results.md) |
| A paired question that catches a broken chat template (E175) | 2026-11-24 | informational | The pair caught a silently broken template and raised no false alarm. | [results/e175-results.md](../results/e175-results.md) |
| Auditing our own tests (E165) | 2026-11-17 | a correction to our own test | Five tests marked models down for following their own instructions; corrected, every setup passed 36/36 tool tasks. | [results/e165-results.md](../results/e165-results.md) |
| CIRU Halo v1.7.1 with 8-bit KV cache on stock Inkling (E191) | 2026-12-01 | did not work | Did not start: the 8-bit KV cache crashes the bundled DSpark drafter at start-up, three times out of three; the maker tested 8-bit only with the DFlash 2 drafter. | [results/e191-results.md](../results/e191-results.md) |
| Tess-4.5 against Inkling-2-Mini, fuller test (E186) | 2026-11-29 | did not work | Tess was better at tool use (96% vs 89%) and memory updates (17 vs 15 of 20), Inkling faster and 15/15 vs 14/15 on coding; neither beats production. | [results/e186-results.md](../results/e186-results.md) |
| AMD's Loom against Halogen and llama.cpp (E163) | 2026-11-16 | not adopted | Loom reads long prompts 2.7 times faster than llama.cpp but is not faster than Halogen. | [results/e163-results.md](../results/e163-results.md) |

