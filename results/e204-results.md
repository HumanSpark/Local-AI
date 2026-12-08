<!--
File: results/e204-results.md
Purpose: Results of E204 - the hard coding bank (E167's ten large changes) rerun with an explicit reply budget, plus the control and repeat of Amendment 1.
Project: sparkbench | Date: 2026-12-07
Overview: scored against results/e204-prereg.md P1-P7 from the task records in results/e204/raw/{KFL,HQ4}/,
results/e204/control/raw/KFL/ and results/e204/repeat/raw/KFL/ (fields `status`, `stop_reason`, `wall_time`) and the
server logs (replies of exactly "mtp 8192 tok"). Pass = the task's own tests went from failing to passing
(`verify.after_rc == 0`), read from the records, not from exit codes.
-->

# E204 results: the hard coding bank with a reply budget

## In plain English

Production (Qwen3.8 Flash-Next on Halogen) scored 5 of 10 on the hard coding bank in E167. Every one of those five
failures had a reply stopped at exactly 8,192 tokens, which was Halogen's default limit for a request that names none.
With a 65,536-token budget, production scores **9 of 10**, and no reply is cut. Qwen4 (4-bit ht4 file) on Halogen 0.22.0
also scores 9 of 10.

The owner asked for proof that the limit was the cause. We ran the five failed tasks twice more on the same day: once
with no budget (the old condition) and once with the budget.

- **No budget:** 3 of 5 passed. Two replies hit 8,192 tokens exactly, and those two tasks are the two that failed.
- **With the budget:** 5 of 5 passed. No reply was cut; the longest was 16,688 tokens.

So the limit does cause failures: across E167 and today, all 7 tasks with a cut reply failed, and the same tasks pass
when the budget is set. But it does not bite every time. Whether a reply runs past 8,192 tokens varies from run to
run: it happened on 5 of these 5 tasks in E167 and on 2 of 5 today. Two of our own predictions assumed it would bite
at least 3 times today, and they missed.

The fix is live since 7 Dec: production now defaults to 65,536 (checked: a request with no limit ran to 27,859 tokens
and ended normally), and tools/local-code sends 65,536 itself.

## Scores

| Run | Model on engine | Budget | Passed | Cut replies | Mean time per task |
|---|---|---|---|---|---|
| E167 (reference) | Flash-Next on Halogen 0.18.23 | none (8,192 default) | 5/10 | 5 | - |
| E204 main | Flash-Next on Halogen 0.18.23 (arm KFL) | 65,536 | **9/10** | 0 | 584 s |
| E204 main | Qwen4 ht4 4-bit on Halogen 0.22.0 (arm HQ4) | 65,536 | **9/10** | 0 | 520 s |
| Control, the five E167 failures | Flash-Next on Halogen (KFL) | none (8,192 default) | 3/5 | 2 | 648 s |
| Repeat, the same five | Flash-Next on Halogen (KFL) | 65,536 | **5/5** | 0 | 625 s |

Failures: E204 main, Flash-Next: another GPU job-5ca87050b (`model-error`; it passed in the repeat). Qwen4: another GPU job-390973aee
(`model-done`, tests still failing). Control: workstation-dotfiles-a0d0e6f0d and another GPU job-5ca87050b, both `length-cut`.

## Predictions

- **P1** (Flash-Next `pass_count` >= 6): 9. HELD.
- **P2** (Flash-Next length stops = 0 across 10 records): 0. HELD.
- **P3** (Qwen4 `pass_count` within 1 of Flash-Next): 9 v 9. HELD.
- **P4** (Qwen4 mean `wall_time` below Flash-Next): 520 s v 584 s. HELD on the field; the 11% gap is inside
  run-to-run spread, so no speed difference is claimed.
- **P5** (control: at least 3 of 5 records length-cut, and the server log shows replies of exactly 8,192): 2 of 5,
  and 2 such replies in the log. **MISSED** (the cut was present, on fewer tasks than predicted).
- **P6** (control `pass_count` <= 2): 3. **MISSED.**
- **P7** (repeat `pass_count` >= 3 with 0 length stops): 5, 0. HELD.

The prereg's reading rule needed P5, P6 and P7 together to say "the cap caused the E167 failures". Two missed, so the
claim is the narrower one above: a cut reply fails its task (7 of 7), the budget removes the cuts, and how often a
reply is cut varies between runs.

## Not claimed

- One run per condition; a task can pass or fail between identical runs (another GPU job-5ca87050b failed once with the
  budget and passed once).
- The control ran 08:52-09:50Z, before production's default changed, so it measured the old 8,192 condition as intended.
- Nothing here compares against a frontier model; E167's frontier figures are not re-run.
