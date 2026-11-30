<!--
# File: results/e184-results.md
# Purpose: Results of E184 - Magnitude serving production's model (Flash-Next) with a 48 GiB memory cap, streaming the rest from SSD.
# Project: sparkbench | Date: 2026-11-26
#
# Overview: Scores results/e184-prereg.md against results/e184/raw/speed-r{1,2}.json, results/e184/hardware.txt,
# results/e184/models-show-*.txt and results/e184/raw/gtt-peak.txt. Window 16:40:39-17:10:50Z, Magnitude 0.3.5 image
# (sha256:c5de0c6e...), kernel 7.0.0-44. Relay restored and probe-verified 17:12:10Z (by hand - see Incidents).
-->

# E184 RESULTS - Magnitude, SSD expert streaming

## In plain English

Magnitude works on this machine. Given only 48 GiB of memory for production's 104 GiB model, it kept about 38 GB of
the model in memory and read the rest from the SSD as it went, and it stayed inside the limit. It writes at about 7.5
words-per-second-equivalent tokens a second after a long document and 12 on a short one, close to the 10 it predicted
for itself before loading. That is usable for unattended work but far slower than production (56 tokens a second, the
whole model in memory). The point is what it frees: the same model ran in less than half the memory, which is the
first route we have to models bigger than this box's 112 GiB GPU limit.

## Results (decode tok/s, client-timed; r1 / r2)

| Case | Magnitude, 48 GiB cap | llama.cpp, all in memory (E174 tg128) | Production Halogen (E163 HS) |
|---|---|---|---|
| Short answer (D1500) | 11.98 / 11.83 (114 tokens written) | 26.7 | 56.3 |
| After 8K (P8K) | 7.37 / 7.61 | 25.9 (d8192) | 58.6 |
| After 32K (P32K) | 7.52 / 7.74 | 25.0 (d32768) | 49.9 |

Prefill (r1): P8K 262.7, P32K 267.0, D1500 113.9 tok/s (production 1,579 / 879 / 663). r2 prefill was the same
(269 / 258 / 114): Magnitude did not serve the repeated prompts from a cache, unlike llama-server (E183 A2).
Placement (Magnitude's own report): 38.1 GB in unified memory, 44.1 GB streamed from SSD, 29.2 GB stays on SSD;
"experts this machine allows 43%". GTT peak 47,500 MiB (46.4 GiB). Load took about 5.5 min (17 s to Ready after the
first GTT growth; most of it before GPU memory moved, likely its first-launch tuning).

The llama.cpp and production columns are different rulers (llama-bench tg128; production with its MTP drafter), so
they bound the picture rather than give exact ratios.

## Predictions

- **P1 HELD.** `hardware.txt`: "48 GB unified memory - Vulkan GPU acceleration - in use", Radeon 8060S.
- **P2 HELD.** GTT peak 46.4 GiB, under 60 GiB; the container cap bound GPU memory too.
- **P3 HELD.** D1500 decode 11.9 < 26.7.
- **P4 HELD.** Every decode figure above 5 (lowest single request 6.62).
- **P5 HELD.** Predicted ~10 tok/s; measured 11.9 (D1500, +19%) and 7.4-7.7 (P8K/P32K, -23 to -26%).

## Incidents

- The first speed run failed on a shell path error before sending anything; the run that followed was the first real
  request and is reported as r1 (cache-cold).
- **Production stayed down ~80 s longer than needed.** `run_e184_magnitude.sh down` read `status | grep` under
  pipefail; `status` exits non-zero while the window is open, so down reported "window was not open" and skipped the
  restore. Restored by hand, probe-verified 17:12:10Z. Fixed (capture the text, then grep). The same bug would have
  disabled the watchdog's 90-minute auto-restore.

## Limits

One cap (48 GiB), no drafter (Magnitude recommends its own 2.8 GB MTP drafter for this model; the poster's 56 tok/s
used one), one quant (4-bit), one prompt set, single user. No quality check (same weights, so outputs should match;
not verified). Not tested: Magnitude with no cap (is it faster than llama.cpp in memory?), with the drafter, or with
a model bigger than 112 GiB.

## Next (owner's call)

1. Same model, Magnitude's recommended MTP drafter (2.8 GB, fetched and gate-scanned first), same cap.
2. No cap, whole model in memory (over the 60 GiB line: owner at the power button) - Magnitude vs Halogen head to head.
3. A model bigger than 112 GiB under a cap - the case only streaming can reach.
