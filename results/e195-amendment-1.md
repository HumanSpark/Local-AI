<!--
# File: results/e195-amendment-1.md
# Purpose: E195 amendment 1 - coding pass (and then knowledge work) on the nine non-reference arms, declared before it runs.
# Project: sparkbench | Date: 2026-12-01
#
# Overview: The frozen prereg (results/e195-prereg.md) held $3.70 for a coding pass "declared before it runs". The owner,
# 2026-12-01 ~19:50Z, after reading results/e195-results.md: "Coding tests on all except kimi. Go", "Then knowledge
# work", "If zdr, it's ok". The prereg is not edited. Runner results/e195/coding.sh. STATUS: FROZEN before any call.
-->

# E195 AMENDMENT 1 - coding, then knowledge work

## In plain English

The nine cheaper models now try the same real repo fixes our local and cloud coding agents were tested on, easiest
bank first. Kimi K3 is not re-run, by the owner's choice. The comparison points are the earlier cloud runs on the same
banks: Sonnet 5.5 (E154), Opus 5.5 (E156) and GPT-6.1 Sol (E167). After coding, the knowledge-work suites follow under
amendment 2, which will be written before they run.

## Data

The coding banks are the owner's private repos (clearmail, sparkforge, voxmachina, workstation-dotfiles and others).
The owner allowed this on a zero-data-retention route ("If zdr, it's ok"). Every call carries `zdr: true`,
`data_collection: deny`, the pinned hosts from the prereg and `allow_fallbacks: false`. Full transcripts quote repo
code, so they go only to the gitignored `results/e195/transcripts/`. The committed task files are stripped by
tools/strip_task_transcripts.py, as for E154-E188.

## Procedure

- **Harness.** tools/coding_harness.py, unchanged, `--isolate podman`, per-task timeout 1200 s. Endpoint
  https://openrouter.ai/api/v1 with the key from the vault.
- **Request body.** `--extra-body` is `{"usage":{"include":true},"max_tokens":16000,"provider":{"order":[hosts],
  "allow_fallbacks":false,"zdr":true,"data_collection":"deny"}}`. Sampling is the provider default (`--sampling '{}'`).
  Thinking is the model's default.
- **Ladder** (coding-bank rule: easiest first, never the hard bank alone):
  1. E154 bank, 15 tasks (results/e154/bank.jsonl), all nine arms, cheapest first.
  2. E156 bank, 10 tasks: only arms with E154 >= 12/15.
  3. E167 hard bank, 10 tasks: only arms with E156 >= 6/10.
- **Ceilings.** One harness ledger per arm across all banks (results/e195/coding/ledger/<arm>.jsonl). NL, G4, HF, GF,
  GO and MF get $0.60 each, DF $1.00, Q27 $1.50 and G53 $2.00, $8.10 in total. Spent so far is $4.31, so the worst case
  is $12.41 of the $15. A ceiling stops that arm, and its remaining tasks are reported NOT RUN.
  Correction at 19:58Z, before any model call: the harness keeps a $1.00 reserve per call (CostLedger), so the first
  launch refused every task with 0 calls made and $0 spent. The harness is now given cap + $1.00, so spending still
  stops at the cap above, overshooting by at most one call. Two empty stub files were deleted.

## Predictions (each names its field; pass = task file `"passed": true`, missing file = NOT RUN)

1. **C1:** at least one arm priced at or under $0.60/M output passes >= 13/15 on the E154 bank (Sonnet 15/15).
2. **C2:** G4 (the speed/cost pick) passes >= 12/15 on the E154 bank.
3. **C3:** no arm matches GPT-6.1 Sol's 10/10 on the E167 bank (results/e167-results.md); arms not reaching E167 count
   as not matching.
4. **C4:** every arm's coding ledger total is under Sonnet's E154 cost ($1.23) for the E154 bank alone. That is the
   sum of `usage.cost_usd` over its E154 task files.

## Decision use

A backup that cannot code is still a backup for chat and tools. Coding results are reported beside E195's ranking.
They change the recommendation only if G4 falls more than 3 tasks behind the best budget arm on the E154 bank.

## Amendment 1b (owner decision 2026-12-01 ~21:00Z, after NL and G4 had run)

Coding cost far more per task than planned. NL took 36-117 turns on some fixes, where Sonnet took 6-9, and both NL and
G4 hit their $0.60 caps with 5 and 6 E154 tasks not run. The owner chose: "15-fix bank, 7 models". The scope is now the
**E154 bank only**. E156 and E167 are dropped, so **C3 is withdrawn (unscored)**. Q27 and G53 are dropped from
coding. The new caps (harness given cap + $1.00 reserve) are NL $0.90, G4 $0.90, HF $0.80, GF $1.20, GO $1.00, MF
$1.20 and DF $1.70, $7.70 in total. With E195's $4.31 that is $12.01, leaving $2.99 for the light knowledge-work set
(amendment 2). Tasks the old caps stopped (status `budget-exhausted`) are moved aside and rerun. Finished tasks stand.
HF's first task was killed mid-run when the runner stopped, and it reruns. C1, C2 and C4 are scored on the seven arms.
