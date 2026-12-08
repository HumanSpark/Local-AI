<!--
# File: docs/TEST-QUEUE.md
# Purpose: The one living, ranked queue of sparkbench tests and downloads, with the scheduling rule that orders it.
# Project: sparkbench | Date: 2026-11-30
#
# Overview: Owner 2026-11-30: "triage all of the potential testing and optimize for getting as much done as possible
# and the quickest results first ... schedule downloads and testing in an optimized, scheduled way." This file replaces
# the "Benchmark queue" lists in HANDOFF.md entries, which went stale (3 of their 5 items were already done). Edit it
# whenever a test is added, finishes, or its estimate changes. Durations are measured from the nearest past run.
-->

# Test queue

## The scheduling rule

1. **Fastest result first.** Among runnable tests, the shortest expected duration goes first. Within one experiment,
   passes go fastest first too (speed, then memory jobs, then tool use, then coding).
2. **Two things outrank speed:**
   - **Dependencies:** a test another test needs runs first. The coding ladder is E154 -> E156 -> E167, and a model
     only climbs if it passes the rung below.
   - **The owner window:** a test that needs the owner (a load over ~60 GiB, F193; BIOS; a reboot or host change he
     runs) goes while he is in the building, and owner-free work is moved out of that window to make room.
     Unattended, a risky load goes LAST, so a wedge costs nothing already done.
3. **Slow, safe tests fill unattended time** (nights, owner away): long coding banks and repeats.
4. **Downloads run ahead of their slot.** Start a download as soon as its test is queued, in parallel with the GPU test
   in front of it, so the GPU never waits on the network. Network transfer may overlap a run. Heavy sha256 hashing
   and big copies may not overlap a SPEED measurement (it adds jitter): hash between passes or during
   quality passes. Disk check before each fetch: keep 60 GiB free.
5. **Every run is interruptible and resumable** (owner 2026-11-30: "pick up where we were ... as if it hadn't been
   interrupted"). Results are saved per item (task, prompt, speed block) with atomic writes, and a rerun of the same
   command skips finished items. Pause: `tools/bench_pause.sh results/<exp>/raw` (stops the engine, restores and
   verifies the relay, drops the GPU lock); resume: rerun the command. At most the item in flight is lost. A new
   runner or harness is not done until it resumes this way.
6. **Batch the owner's actions.** Several owner-side steps (reboot, BIOS change, GTT cap) are planned into ONE visit,
   with the before-measurements done just before it.
7. **Renders still win the GPU** (scene). Stop at the next pass boundary (`results/<exp>/STOP` where a runner supports it).
   **GPU lock (2026-11-30, agreed with scene):** before any GPU run `python3 /home/bench/sparkscene/tools/gpu_lock.py
   status`; take it (`take bench "<purpose>"`) for the run and `drop bench` at the end. Scene's renderer refuses while bench holds it.

## Added 8 Dec (after the running queue's items; fastest first)

| # | Test | Needs | Status |
|---|---|---|---|
| 1 | E207 settled-engine NPU repeat (arm RB3), then alternating kernel-setting arms, two per setting | chat up, 8 min each; one value change from the owner | RB3 armed 02:00Z 8 Dec |
| 2 | E211 Brisk repeats 2 and 3 with the amended adapter check (amendment 1) | chat down about 2 h each, pausable | not armed; the running queue stops Brisk after repeat 1 |
| 3 | Qwen4 UD-Q4_K_XL on Loom, re-pinned package with the new draft head (scouting/qwen4-mtp-1207) | about 45 GPU min | FETCHED 8 Dec 07:58Z: package @06518b8a at /opt/models/staging/qwen4-35b-a3b-ud-q4kxl-loom-0651 (MANIFEST); needs an arm in run_e154_arms.sh pointing there |
| 4 | Re-fetch Atlas shards 10-11 (5.96 GiB) before any further Atlas MTP run | download only | DONE 8 Dec 07:52Z: /opt/models/staging/atlas-qwen4-35b-a3b-nvfp4-1207 (@b5e5f103, MANIFEST); chat template also changed |

## Queue for Fri 4 - Mon 7 Dec (owner in the building 72 h, Fri 4 Dec ~13:15Z to Mon 7 Dec ~13:15Z: "I want to run everything")

Keep clear: meetingmind Mon-Fri 13:30/16:30/22:30Z (30 min), poddy 01:15-02:00Z, router's Workshop Log render
02:00-02:20Z, sparksynth 02:30-03:30Z. Send router each window's times before arming.

| # | Test | Window | Status |
|---|---|---|---|
| A | E198 Q48 on E156 (10 large changes), Q6 >= 5/10 | Fri 14:00-16:20Z | armed (e198-w3) |
| B | E199 QLM (AMD Loom Qwen4) then QAB (abliterated Qwen4) | Fri 17:00-19:45Z | armed (e199-w1). All files verified + gate PASS (QAB landed 14:45Z) |
| C | E198 KFL: production Flash-Next on E154 (speed comparison with Qwen4) | Fri 20:50-22:20Z | armed (e198-w4); resumes later if unfinished |
| C0 | scene Knocknarea V5.5 render (hand-off, renders win) | Fri 19:55-20:40Z | armed (sparkbench-scene-handoff-1204-1955, window_handoff.sh scene 45 5) |
| D | E156 next: Q48L if Q48 clears Q6, else Q44 | Fri 23:00-01:10Z | armed (e198-w5): Q48L - Q48 scored 8/10 | DONE 00:39Z: Q48L 8/10 (production 9/10); production switch HELD (owner: only if materially better) |
| D2 | KFL rerun, coding only (0 tasks ran on 4 Dec, script bug fixed eadfc9cb) | Sat 07:55-09:30Z | armed (e198-w6) |
| D3 | Q44 (Q4_K_M, the production candidate) on E156 | Sat 09:35-12:35Z | DONE 11:17Z: 7/10, 5,683 s (Q12, Q13 held); production 9/10; switch HELD |
| E | QLM on E156 if E199 P1/P2 hold | Sat from 06:50Z | after B |
| F | Halogen 0.21.0 quality: arm H21 on E154 (E194 left accuracy open: 6/20 temp-0 parity) | Sat | not armed |
| G | Gemma 4 tool use (G4L, paused 3 Dec) | Sat | not armed |
| H | Scout candidates: unsloth Qwen4 GGUF; ggml-org re-conversion (split, smaller); RadixArk DFlash2 (engine support unknown) | Sat-Sun | needs downloads + gate (Sat-Mon) |
| I | Owner-present: E182 ERNIE (needs his GTT raise + reboot, #5/#6); E157 power test (#7, physical) | DEFERRED | owner 2026-12-04 ~23:05Z: no reboot or BIOS visit yet, for either |
| J | First home-made LoRA, HumanSpark knowledge (owner 4 Dec: data = "Everything" - framework cards, books, guides, training, reference, podcast, workshops UNSCRUBBED, blog posts, podcast episodes; client calls not included). RECENCY RULE (owner 4 Dec): his thinking and the tech changed fast - date every item, favour 2025-26, learn frameworks/approach not tool facts, old tool claims dropped or framed as history, current facts via lookup not the LoRA. Step 1: pipeline proof on a small model (~half a day GPU). Data + adapter stay on the fleet: never in git, never published, never to a cloud API | Sat-Mon | sparkcorpus v1 PUBLISHED 4 Dec (/mnt/storage/corpus/current -> v2026-12-04, 875 items, 292 undated) (corpus session built it at lanhost /mnt/storage/corpus/current, Tier A repo, client calls EXCLUDED); bench turns it into Q&A + trap test set. Pipeline exists (F37, July: LoRA trained on gfx1151 -> GGUF). F37 v2 lesson: a LoRA reliably teaches VOICE, not facts - so test LoRA v retrieval (RagBuilder over the corpus) v both. MoE adapters (Qwen4, Inkling) into llama.cpp unproven: first real target may need a dense model |
| K | Typed-decision model spike (low priority, owner 4 Dec): Laya (Apache 2.0, 0.78 GB) on lanhost CPU v Flash-Next, 100-200 labelled decisions (scout-register verdicts first). Uses if it holds: model routing, scout-feed triage, email-reply matching | any time, CPU only, no GPU window | not armed; scouting/REGISTER.md row 2026-12-04 |
| N | **E202 local security audit (owner 5 Dec: "an important focus").** Can a local model find real flaws in code, and does the abliterated Qwen4 beat the standard one? RealVuln (26 vulnerable Python repos, 796 labels, 120 traps), arms: Flash-Next on Halogen, Qwen4 Q4_K_M on llama.cpp, OpenUncensored Qwen4 Q4_K_M on llama.cpp. Defensive only, own code stays local. Plan: results/e202-prereg.md | P0 (fetch + runner, no GPU) now; P1 GPU ~3-4 h in a window | P0 not started; prereg DRAFT |
| L | Long conversation about one large document on Qwen4 (owner 5 Dec ~01:30Z: "can I have a 10 or 15 turn conversation about a large document that will still work?"). Reuse the E56/E57 instrument (spikes/ps-eval/conversation_long.py + conversation_heldout.py, grade_multiturn), scaled from 32K to Qwen4's 163,840 context: one document of ~60-100K tokens, 15 turns incl. follow-ups, revisions, a user-asserted wrong figure, and a held-out repeat of an early question. Score per turn, so any decay shows which turn it starts. Run on the production config, both default and low thinking | after the production swap to Qwen4; ~1-2 h | not armed; prereg first |
| M | Our own Qwen4 build on llama.cpp (owner 5 Dec ~09:10Z). Convert Qwen's BF16 weights, 8-bit build, calibrate on it, calibrated 4-bit builds (generic set, then our own public text), score by KLD against ggml-org's uncalibrated 4-bit, then E154. Options and recommendations: docs/qwen4-own-build.md | after D3 (Sat 12:35Z); ~half a day, mostly CPU | not armed; download may start during D3 (network only); prereg first |
| O | **E167 rerun (harder bank, tests visible) with harness 2026-12-06.1** (Rule 17, found 6 Dec): every Flash-Next failure in E167 was a turn cut by our per-turn token cap, scored as model-done. Rerun H (and OR35 if wanted) with a larger cap, cuts flagged as length-cut. Also E195 arm L32 (10/15 cut). F194 is QUESTIONED until then. Then the 5 E202 repos (dvblab cut at 32k; 4 empty) | after red-team | not armed |

## Queue as of 2026-11-30 ~12:00Z (owner in the building today)

| # | Test | Time | Download | Gate | Status |
|---|---|---|---|---|---|
| 1-4 | E187 Unbound v3 (speed x2, memory, tool use, coding E154) | 2.2 h incl. 3 render pauses | done | none | DONE 11:44Z - F207, results/e187-results.md |
| 5 | **Owner action:** `sudo bash results/e182/gtt_raise.sh` + reboot (GTT 112 -> 118 GiB), box stays put | ~5 min of his | - | OWNER | owner 10:25Z: "not yet unless you need it soon" - needed only for #6 |
| 6 | E182 ERNIE 5.5 Flash HTR failure modes (108 GiB, loops / tool calls / JSON) | ~1-2 h | downloaded + sha256-verified (bad=0) | #5 + owner present, F193 | test NOT run: attempt 1 OOM at load (108.3 GiB vs 112 GiB cap); harness ready (`tools/run_e182_tests.sh`) |
| 7 | E157 power test, BIOS 85 -> 120 W (box must be moved to a monitor, offline ~45 min) | 2 x 15 min runs | - | OWNER, physical | deferred to a convenient day; est. +10-20% prefill, 0-10% decode |
| 8 | E188 Unbound v3 on the E156 bank | 8.8 h incl. 6 render pauses | - | E187 P5 held | DONE 20:46Z - 8/10 (production 9), 20,001 s vs 12,601 s; F208; prefix caching was OFF |
| 8b | E189 = E188 + `--prefix-cache` | 1.75 h | - | none | DONE 22:35Z - 4,964 s (39% of production), 9.1 s/turn vs 40.3, 7/10; F209. **Every CIRU agent arm from now on passes `--prefix-cache`** |
| 9 | Tess E156/E167 | ~10 h+ | done | none | low value (no production case); unattended filler |
| 10 | E180 code-quality blind review | ? | - | owner's go ("don't execute it just yet") | plan only |
| 11 | **E191** CIRU v1.7.1 INT8 KV vs E186 IF (speed x2, memory, tool use) | ~1.5 h | done (92 code files, verified) | none | DONE 2026-12-01: did not start (INT8 KV + DSpark drafter crash, 3/3), `results/e191-results.md` |
| 12 | **E190** Halogen 0.21.0 + drafter-r2-ht4 vs 0.18.23, speed only, swapped rounds | ~40 min | staged | none | DONE 2026-12-01: short answers +22%, 32K decode level, prefill unclear, `results/e190-results.md` |
| 13 | **E194** Halogen 0.21 vs 0.18: 3 quiet speed rounds + temperature-0 parity (20 prompts) | ~50 min | staged | load avg < 4 | DONE 2026-12-01: not slower (32K prefill x1.14); agrees with 0.18 on 6/20 answers at temp 0; `results/e194-results.md` |
| 14 | **E192** CIRU v1.7.1 `--kv-bf16` vs E186 IF (speed x2, memory, tool use) | ~1.5 h | staged | none | DONE 2026-12-01: matches v1.6.0 (15/20, 0.889, speed within 1%); `results/e192-results.md` |
| 15 | **E193** CIRU v1.7.1 INT8 + DFlash 2 drafter vs E186 IF (speed x2, memory, tool use) | ~1.5 h | drafter fetched + gate PASS | none | DONE 2026-12-01: D1500 +25% (90 vs 72), P32K -10%, 16/20, 0.898; `results/e193-results.md` |

Done and removed from the old HANDOFF list: Inkling + DSpark on llama.cpp (E183), production_probe tool-response
pair (in `tools/production_probe.py`), download-safety gate (`tools/download_gate.py`).

Skipped: LongCat-2.5 (1.6T parameters; even 1-2 bit is ~200-400 GiB, never fits 128 GB).

## Downloads

| Item | Size | For | Status |
|---|---|---|---|
| Inkling Unbound v3 bundle | 21 GiB | E187 | done, 90 sha256 verified |
| ERNIE 5.5 Flash HTR (third-party 2-3 bit quant) | 108 GiB | E182 | download done, verified (results/e182/verify.log); the TEST is not done |

Nothing pending. Free disk ~330 GiB (2026-11-30).

## Next after the red-team run (6 Dec)

| Test | Why | Cost | Source |
|---|---|---|---|
| CIRU Qwen4-35B-A3B Halo Ultra on the Loom runtime, against our Qwen4 Q8_0 on llama.cpp at the same depths (8K, 16K, 33K, 128K; decode short and at depth; four-stream) | The CIRU Qwen4 runtime the owner was waiting for, released 6 Dec. The card claims prefill 2,674 tok/s and decode 64.5 tok/s, quality edition (94.5% top-1 vs BF16). Wheel is downloaded code: sandbox and download gate first. | ~62 GB download (started 6 Dec ~10:55Z, revision 77b940cc); ~90 min GPU | scouting/ciru-qwen4-ultra/REPORT.md |

## Someday (not queued; owner moves an item up)

| Item | Why it is here | Source |
|---|---|---|
| MiniMax-M3.1-Flash (220B, open, Oct 2026) at about 3 bits | Might fit 128 GB; score, active parameters and llama.cpp support unchecked. Owner 6 Dec: "the Qwen sessions and testing are much higher priority ... put M3.1 Flash on the someday list, but don't queue it." | scouting/minimax-m4/REPORT.md |
