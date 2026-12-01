<!--
# File: results/e190-prereg.md
# Purpose: Pre-registration for E190 - is Halogen 0.21.0 (with its new draft head) faster than production's 0.18.23?
# Project: sparkbench | Date: 2026-11-30
#
# Overview: Speed only. Arm HS = production's Halogen image 0.18.23 (sha256:b53c96ed...) on the v2 checkpoint, the E163
# speed block (tools/e163_speed.py); arm H21 = the same with image 0.21.0 (sha256:382e8296...), which uses the draft head
# qwen38-flash-next-drafter-r2-ht4.hgn now beside the checkpoint (README: "the draft head (0.20.7 on)"). Same weights,
# same mount, same flags. Two rounds in swapped order (r1: HS then H21; r2: H21 then HS). STATUS: FROZEN before any
# E190 model call.
-->

# E190 PRE-REGISTRATION - production's engine, two versions apart

## In plain English

Production runs Halogen 0.18.23. Its maker has since shipped 0.21.0 with a new "draft head", the small helper that
guesses ahead so the big model can confirm several words at once. This measures whether the new version answers
faster on the same model and the same tests. It only measures speed; a production switch would need quality checks
and the owner's OK.

## Setup

- `tools/run_e154_arms.sh HS H21` with `E154_KW_SUITES=" "` (speed block only), E154_RAW `results/e190/raw-r1`; then
  `H21 HS` into `results/e190/raw-r2`. Runner opens/restores the relay window, takes the GPU lock, resumable.
- Weights `/opt/models/staging/halogen-qwen3.8-flash-next-v2/` (v2 checkpoint unchanged since E153; drafter-r2-ht4
  added 2026-11-30, sha256 6feed319...). Images pinned by digest (manifests/MANIFEST.md).
- Run after 02:50 UTC (poddy's chatterbox renders 01:15-02:00 and 02:30 must not be disturbed).

## Predictions (fields: `raw-r{1,2}/<arm>/speed.json` `summary.<block>.decode_tps|prefill_tps`)

1. **P1 short answers faster:** mean of r1 and r2 `summary.D1500.decode_tps` for H21 >= 1.05 x the same mean for HS,
   AND the H21-HS gap exceeds the larger of the two arms' r1-r2 differences (spread rule).
2. **P2 no long-context regression:** H21 mean `summary.P32K.decode_tps` >= 0.97 x HS mean.
3. **P3 no prefill regression:** H21 mean `summary.P32K.prefill_tps` >= 0.95 x HS mean.

If H21 fails to start or serve, that is the result. Deviations are findings.
