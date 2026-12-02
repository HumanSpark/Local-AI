# Memory (r6.12)

Keeping an assistant's notes about a person up to date without inventing or keeping rejected facts.

**Against the frontier:** Not compared yet. ([how it compares](../FRONTIER.md))

## What works best now

- **In production: Qwen3.8-Flash-Next** on Halogen (Halogen's own checkpoint, community template, effort low), since 2026-11-04.
  Why: Best local result on all three coding banks (15/15, 9/10, 5/10), passed the everyday-work tests at effort low in a third of the time, and runs fastest on Halogen.
- **Best alternative: Inkling-2-Mini** on llama.cpp (Q8_0, our conversion), since 2026-11-21.
  Why: No mistakes on fifty memory jobs, but 6.5 times slower than production and no answer on 5 of 20 updates.

## The experiments behind this, best results first

| Experiment | Date | Result | What happened | Evidence |
|---|---|---|---|---|
| Keeping an assistant's memory up to date (E170) | 2026-11-21 | in production | Production made one mistake in fifty and kept the nightly job. | [results/e170-results.md](../results/e170-results.md) |
| Open-weights models in the cloud: a cheaper backup, and what they can do now (interim) (E195) | 2026-12-02 | works, with caveats | Interim: Hunyuan 4 Flash solved all 15 everyday fixes for $0.10 and matched production on documents and conversation; DeepSeek V4.1 Flash also 15/15; Gemma 4, gpt-oss-120b and Nemotron Lightning fall short. 17 more models still running. | [results/e195-results.md](../results/e195-results.md) |
| CIRU Halo v1.7.1 with 16-bit KV cache on stock Inkling (E192) | 2026-12-01 | works, with caveats | With its 8-bit memory switched off, v1.7.1 matches v1.6.0: memory updates 15 of 20, tool use 0.889, speed within 1%; the 8-bit memory is the only change that matters. | [results/e192-results.md](../results/e192-results.md) |
| CIRU Halo v1.7.1 with 8-bit KV and the DFlash 2 drafter (E193) | 2026-12-01 | works, with caveats | The maker's tested pairing works: short answers 25% faster (90 vs 72 tok/s), 32K decode 10% slower (48 vs 53), memory 16 of 20 and tool use 0.898, with 41% less KV memory; not a production switch. | [results/e193-results.md](../results/e193-results.md) |
| Inkling-2-Mini Unbound v3 against stock Inkling (E187) | 2026-11-30 | works, with caveats | Thinks a third as much with equal or better results (tool use 94% vs 89%, memory updates 18 vs 15 of 20, coding 14 vs 15), finishes jobs about 3x sooner, but writes each token 23% slower; not a production switch. | [results/e187-results.md](../results/e187-results.md) |
| Tess-4.5, a fine-tune of Inkling, quick test (E185) | 2026-11-28 | inconclusive | On the same engine, Tess applied 17 of 20 memory updates against Inkling's 15, at the same speed; one run, memory jobs only. | [results/e185-results.md](../results/e185-results.md) |
| CIRU Halo v1.7.1 with 8-bit KV cache on stock Inkling (E191) | 2026-12-01 | did not work | Did not start: the 8-bit KV cache crashes the bundled DSpark drafter at start-up, three times out of three; the maker tested 8-bit only with the DFlash 2 drafter. | [results/e191-results.md](../results/e191-results.md) |
| Tess-4.5 against Inkling-2-Mini, fuller test (E186) | 2026-11-29 | did not work | Tess was better at tool use (96% vs 89%) and memory updates (17 vs 15 of 20), Inkling faster and 15/15 vs 14/15 on coding; neither beats production. | [results/e186-results.md](../results/e186-results.md) |

