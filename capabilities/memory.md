# Memory (r6.8)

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
| Inkling-2-Mini Unbound v3 against stock Inkling (E187) | 2026-11-30 | works, with caveats | Thinks a third as much with equal or better results (tool use 94% vs 89%, memory updates 18 vs 15 of 20, coding 14 vs 15), finishes jobs about 3x sooner, but writes each token 23% slower; not a production switch. | [results/e187-results.md](../results/e187-results.md) |
| Tess-4.5, a fine-tune of Inkling, quick test (E185) | 2026-11-28 | inconclusive | On the same engine, Tess applied 17 of 20 memory updates against Inkling's 15, at the same speed; one run, memory jobs only. | [results/e185-results.md](../results/e185-results.md) |
| CIRU Halo v1.7.1 with 8-bit KV cache on stock Inkling (E191) | 2026-12-01 | did not work | Did not start: the 8-bit KV cache crashes the bundled DSpark drafter at start-up, three times out of three; the maker tested 8-bit only with the DFlash 2 drafter. | [results/e191-results.md](../results/e191-results.md) |
| Tess-4.5 against Inkling-2-Mini, fuller test (E186) | 2026-11-29 | did not work | Tess was better at tool use (96% vs 89%) and memory updates (17 vs 15 of 20), Inkling faster and 15/15 vs 14/15 on coding; neither beats production. | [results/e186-results.md](../results/e186-results.md) |

