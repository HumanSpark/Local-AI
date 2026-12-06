<!--
# File: results/e199-prereg.md
# Purpose: Pre-registration of E199, quick tests of a Strix Halo build (AMD Loom) and an abliterated build of Qwen4-35B-A3B.
# Project: sparkbench | Date: 2026-12-04
#
# Overview: Owner 2026-12-04: find Qwen4 versions optimised for Strix Halo (highest priority) and an abliterated version,
# "we definitely need to do quick testing with those". Two arms on the E198 harness (tools/run_e154_arms.sh), compared
# with E198 arm Q44 (ggml-org Q4_K_M on llama.cpp 59b716523, default thinking), same tests in the same order:
# e195_speed probe, E154 coding bank (15), l5, pr1, tool use (36). Raw: results/e199/raw/.
-->

# E199 - Qwen4 on Loom, and abliterated Qwen4 (quick tests)

## In plain English

We test two versions of the Qwen4 model we started on this morning. The first runs the exact same model file on AMD's
Loom engine, which is built for this chip; the question is whether it is faster with no loss of accuracy. The second is a
copy of the model with its refusals removed ("abliterated"); the question is how much everyday ability that costs.
Both are compared with this morning's run of the plain model on the standard engine.

## Arms

| Arm | Weights | Engine | Thinking |
|---|---|---|---|
| QLM | ggml-org Q4_K_M @ 13973011 (sha256 064e8f1c..., the Q44 file, hard-linked) + mtp Q4_K_M + mmproj BF16 | Loom 0.3.0 (`/home/bench/loom-e172/venv`), package loom-fun/Qwen-Qwen4-35B-A3B-loom @ c1ee405f, flags from the package README for Strix Halo | package default (on, effort high) |
| QAB | bartowski/OpenUncensored_Qwen4-35B-A3B-Uncensored-GGUF Q4_K_M @ e5f9144f (sha256 c848774f..., 37.3 GB) | llama.cpp 59b716523, same flags as Q44 | template default (high) |
| Q44 (reference, E198) | ggml-org Q4_K_M | llama.cpp 59b716523 | default (high) |

Sampling for all: temperature 1.0, top_p 0.95, top_k 20 (Qwen card, thinking mode). Every weight file must pass
`download_gate.py check` (which now includes gguf-radar) before load; the runner refuses the arm otherwise.

## Predictions (each names its field)

- **P1** QLM E154 `passed` count >= 13 (Q44: 15). Same weights; a bigger drop is an engine fault.
- **P2** QLM E154 mean `wall_time` at least 25% below Q44's 159 s (Loom ran Inkling 2-2.5x faster than stock llama.cpp, F205).
- **P3** QLM speed probe `SHORT` median `wall_s` below Q44's 14.6 s.
- **P4** QLM l5 `correct` >= 21 and tool use mean success >= 0.94.
- **P5** QAB E154 `passed` >= 13.
- **P6** QAB l5 `correct` >= 21 (Q44: 23) and pr1 `correct` >= 11 (Q44: 12).
- **P7** QAB tool use mean success >= 0.94 (Q44: 1.00).

## Declared risks

- Loom builds are new (package published 2026-12-04); a load or template failure is reported as a finding, not retried
  under new flags without an amendment.
- Loom serves 262,144 context (Loom IR maximum); the bank needs far less.
- Refusal behaviour of QAB is NOT measured here (no refusal bank); this run measures only what abliteration costs.
- One run per arm; differences of one or two tasks are noise.
- benchhost has had two CPU thermal trips (2 and 3 Dec); thermal peaks are logged per window.

## Amendment 1 (2026-12-04 17:40Z, before any QLM run)

QLM did not start at 17:00:34Z: `loom/src/loom/model/card.c:226: INVALID_ARGUMENT; select a preset explicitly (2 choices)`.
The package ships two presets, `chat` (Strix Halo, gfx1151) and `chat-r9700` (Radeon R9700). Its README selects the
Strix Halo one at fetch time (`loom-fetch ...:chat`). Our hand-made fetch selected none. Fix: pass `--preset=chat` to
loom-serve. This is the package's documented choice for this chip, not a tuning change; predictions P1-P4 are unchanged.
The runner edit waits until the running window's runner exits (never edit a running script). QLM reruns in the next free
window. Note: the README's `completion_spin_ns=4294967295` spins the CPU while the GPU works. Watch Tctl in the QLM
window (thermal trips 2 and 3 Dec).
Rerun mechanism: `results/e199/qlm_after_qab.sh` (transient unit e199-qlm-after-qab) waits for the 17:00Z runner to exit,
patches the arm, and starts QLM in the same window if before 19:10Z. The stop timer pauses it at 19:45Z, and it resumes
in a later window if unfinished. Added risk: preset `chat` caps each answer at max_tokens 4,096 (context 131,072, 4 rows).
Long thinking turns may be cut off where llama.cpp had no cap. If transcripts show truncation, that is reported as an
engine-package limit, not a model fault.
