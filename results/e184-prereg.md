<!--
# File: results/e184-prereg.md
# Purpose: Pre-registration for E184 - can Magnitude serve production's model on this box with half its weights on the SSD?
# Project: sparkbench | Date: 2026-11-26
#
# Overview: Written before any run. Owner: "definitely test magnitude" (2026-11-26). Scout record
# scouting/magnitude/REPORT.md. Engine, image and model provenance: manifests/MANIFEST.md "E184". Runner
# tools/run_e184_magnitude.sh (up / down + watchdog). Image gate-scanned and CLEARED with reason (Rule 16).
-->

## In plain English

Magnitude claims it can run a model bigger than the memory you give it, by keeping the busiest parts in memory and
reading the rest from the SSD as it goes. We test that claim with production's own model (Flash-Next, a 104 GiB file)
and only 48 GiB of memory allowed, so roughly half of it has to come off the disk. The questions are: does it run on
this chip at all, does it stay inside the memory it was given, and how fast is it compared with the same model held
fully in memory?

## Configuration

- Engine: Magnitude 0.3.5 Docker image (linux/amd64 sha256:c5de0c6e...), Vulkan via /dev/dri (Magnitude does not use
  ROCm), run rootless with podman, container memory cap `-m 48g` (Magnitude plans to the cap and keeps 10% back).
- Model: Qwen3.8-Flash-Next UD-Q4_K_XL, 4 GGUF shards, 103.7 GiB, mounted read-only (the file production's
  llama.cpp arms used; Magnitude's own catalog lists this repository). No new weights.
- Drafter: `none` (no speculative decoding). A drafter would be downloaded automatically, unscanned; drafting is a
  later arm only if this one runs.
- Ruler: tools/e163_speed.py (E139 prompts, client-timed), thinking off by the auto-off probe, run twice (r1, r2;
  prefill from r1 only, decode from both - E183 A2).
- Production down for the window (relay idle-down); the watchdog restores it after 90 min regardless.

## Safety

- The cap is meant to keep GPU memory well under the 60 GiB F193 line, so the owner need not be at the power button.
  The watchdog kills the container if GTT passes 60 GiB. If that fires, it is a finding (the cap does not bind GPU
  memory) and no retry happens without the owner.
- No other GPU or heavy disk work beside it; sparkscene has said GPU free (16:41Z).

## Predictions (field named for each)

- P1 `hardware.txt`: Magnitude reports the Radeon 8060S over Vulkan as its GPU (not CPU-only).
- P2 GTT peak (window.log/watchdog) stays under 60 GiB with `-m 48g`.
- P3 `D1500.decode_tps` (mean of r1, r2) is BELOW 26.7, llama.cpp's tg128 with the whole model in memory (E174):
  streaming half the experts costs speed on this SSD.
- P4 `D1500.decode_tps` is above 5: the caching and prefetch keep it usable rather than "a couple of tokens a second".
- P5 Magnitude's own predicted decode speed for this model and cap (`models show`, recorded before load) is within
  30% of the measured `D1500.decode_tps`.
- Reference only, not a prediction: production on Halogen, same ruler, D1500 decode 56.32 (E163 HS).

A deviation from any prediction is a finding.

## Stop rules

- No GPU detected, or the model is refused as unsupported: report P1 or "not supported" and stop.
- Not loaded within 45 min: stop, `down`, report.
