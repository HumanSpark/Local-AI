# E208 pre-registration - what temperature should we run at? A coding sweep, plus Halogen's default

**Date:** 2026-12-07 (written ~02:25Z, before any run) | **Status:** PRE-REGISTERED (coding half); writing half
awaits the owner's OK, because its judges are paid cloud models

**Amendment 1 (2026-12-07 ~02:30Z, before Part 2 or 3 ran):** Part 1 ran as written (results/e208/halogen-default.json,
plus a temperature-1.0 control set added the same minute). Parts 2 and 3 are SUPERSEDED by the staged programme in
docs/plans/2026-12-07-sampling-programme.md (owner's brief, 7 Dec). Changes: the bank moves from E154 to E156 because
E154 is at ceiling; 0.6 is added; the owner's three objectives and per-task paired reporting are added. Each stage
(B-F) gets its own pre-registration (results/e208b-prereg.md etc.) before it runs. Nothing below Part 1 is scored
from this file.

## In plain English

Temperature controls how adventurous a model is when it picks each next word. At 0 it always takes the most likely
word. Higher values let it consider the next most likely ones too, within the limits set by top_k (only the 20 most
likely words) and top_p (drop the unlikely tail).

The owner's instinct is about 0.4 for coding and 0.7-0.8 for writing. That is the classic advice from earlier chat
models. Today's thinking models ship recommending about 0.6-1.0, and Qwen's cards warn that 0 makes thinking models
loop. All our coding scores used one temperature per model, the card's (1.0 for Qwen4 and for production). We have
never measured whether another temperature does better on this box.

Owner, 7 Dec: "something I would like to think about and learn about". This experiment answers it with our own tasks.
It also records what Halogen does when a client sends no temperature at all, which is what everyday chats in Open
WebUI get. The router adds no LLM sampling defaults (/opt/sparkrouter: the only temperature in its code is
Chatterbox's 0.8), so that value is Halogen's own and is recorded nowhere yet.

## Part 1: Halogen's default (read-only, minutes, on the live production server via the router 127.0.0.1:8402)

- One short public prompt (from Local-AI FINDINGS.md), sent 10 times with NO temperature, top_p or top_k, and 10 times
  with temperature 0, both with max_tokens 400 and effort as production.
- Scored field: the number of distinct answer texts in each set of 10 (`distinct_answers`).
- Reading:
  - no-temperature set has distinct_answers >= 5 while the temperature-0 set has <= 3: Halogen's default samples.
  - Both sets show the same small number: the default behaves like greedy.
  - The temperature-0 figure is the control (the "0 is not even repeatable" point is measured, not assumed).

## Part 2: coding sweep (local GPU)

- **Arms:**
  - HQ4: Qwen4 35B-A3B ht4 on Halogen 0.22.0, as E203.
  - KFL: production config, Flash-Next on Halogen 0.18.23, community template, effort low, as E204.
- **Temperatures:** 0, 0.4, 0.7 and 1.0 (1.0 is both cards' value), set with `E154_TEMPERATURE`. top_p 0.95,
  top_k 20 and min_p as each card says, unchanged.
- **Bank:** E154 (15 everyday fixes), 1200 s per task, `--isolate podman`, `E154_MAX_TOKENS=65536`, one attempt per
  task. Three repeats per temperature per arm (4 x 3 x 15 = 180 tasks per arm).
- **Cost estimate:** HQ4 averaged 106 s per task on E154 (E203), about 5.3 h per arm, so about 11 h of GPU for both.
- **Whole-stack record:** every record carries the harness's stack block (harness 2026-12-07.1: the exact params
  sent). A record whose `sent_params.temperature` differs from its run's setting is invalid.
- **Order:** temperatures interleaved by repeat (r1: 1.0, 0.4, 0, 0.7; r2 and r3 rotated), so drift over the night
  (thermal, kernel, other load) does not line up with one temperature.

## Part 3: writing (NOT RUN without the owner's OK)

- The ten client-drafting tasks from the blind-judged drafting test (E197), at 0.4, 0.7 and 1.0, KFL only.
- Same two judges (x-ai/grok-4.7, moonshotai/kimi-k3.1-pro), pairwise against the 1.0 drafts, both orders.
- The judges are paid OpenRouter calls. The E197 judge files carry no cost record, so the cost is stated as unknown
  but small (the whole of E197's drafting was about $0.31 where recorded). Owner, 7 Dec: no paid cloud runs for
  verification; this is new research, so it waits for his explicit OK.

## Predictions (each names its field; per arm, `pass_rate` = passes / valid records across a temperature's 3 repeats)

- **P1:** temperature 0 has the most `length_stops` + `turns >= 40` records of the four (looping shows up as long or
  cut runs), in both arms.
- **P2:** temperature 0 `pass_rate` is below the 1.0 `pass_rate` in both arms.
- **P3:** 0.4, 0.7 and 1.0 `pass_rate` are within the repeat spread of each other, in both arms. The spread is the
  max minus min of the three per-repeat pass counts at 1.0. If 0.4 beats 1.0 by more than that spread, the owner's
  instinct wins on this box.
- **P4:** mean `wall_time` per task at 0 is above that at 1.0 (loops cost time), in both arms.

## Validity

- A task counts only if the model ended it (not `length-cut`, `killed`, `harness-error`).
- Status from verify results, never exit codes (F216).
- A difference is called only if it exceeds the repeat spread (speed and pass claims alike).
- Runs pause before gpu.py quiet windows and resume.
- If Part 1 shows Halogen's default is not 1.0-like, that is reported to the owner as a production finding, not
  left in this file.

## Amendment 1 (2026-12-07 ~15:05Z, before any Part 2 run): presence penalty arm for Halogen

Owner pasted two community posts: Halogen "looping like crazy" on simple replies ("oh wait..." re-thinking), and a
reply that `HALOGEN_PRESENCE_PENALTY=1.5` "seems to resolve looping issues" (credited to @ciruai). Unverified: no
link, Halogen version or model named. None of our Halogen setups sets a presence penalty (checked: run_e154_arms.sh,
window4.sh, sparkrouter-halogen.service, halogen_solo.sh), so every Halogen score to date is at the engine default.

- **Added arm:** Qwen4 35B-A3B ht4 on Halogen with presence penalty 1.5, beside the same arm at the default, at
  temperature 1.0 only, same bank and repeats as Part 2. Set per request if the API accepts `presence_penalty`
  (verify the server applies it, as Part 1 did for temperature); otherwise by the environment variable on the bench
  container. Production is not changed.
- **P5:** with the penalty, `length_stops` + `turns >= 40` records are no more than at the default.
- **P6:** with the penalty, `pass_rate` is within 1 task of the default. A penalty of 1.5 discourages repeating any
  token, and code repeats identifiers by design, so a drop in `pass_rate` is the risk being tested.
- **First, free:** count loop markers in runs already on disk (reasoning length per turn, repeated "wait" restarts,
  turns per task) for Halogen arms, to see whether we have the problem at all.

## Amendment 2 (2026-12-07 ~15:50Z, before any Part 2 run): prompt-lookup drafting arm, as an A/B with the penalty

Owner pasted a second community thread: for Halogen loops, "try -e HALOGEN_PLD_SAMPLED=0", and "A/B turning PLD
sampled off vs presence penalty". Unverified, no version given. PLD is Halogen's prompt-lookup drafting: it proposes
the next tokens by copying text already in the prompt. Our Halogen arms leave it at the default (on); the looped
red-team run's server log shows it active on 814 of 823 requests.

Measured from that log before deciding to test (results/redteam/QD2-REPO-defence-REPO.serverlog, fields
`pld N rounds, A acc/round`): tokens accepted from lookup drafting were 9% of output in the 133 requests before the
loop and 46% in the 684 loop requests. That is what a loop would produce whatever its cause (repeated text is exactly
what lookup drafting finds), so it is a correlation, not a cause. It is the reason the arm is worth a slot.

- **Arms, all Qwen4 35B-A3B ht4 on Halogen, temperature 1.0:** (a) default; (b) presence penalty 1.5 (Amendment 1);
  (c) `HALOGEN_PLD_SAMPLED=0` on the bench container; (d) both. Same bank and repeats.
- **Loop measure for every arm:** `results/redteam/loopcheck/loopcheck.py` output where the harness is Claude Code, and
  `length_stops` + `turns >= 40` for the coding bank. The server's startup line must show the setting applied, or the
  arm does not run.
- **P7:** arm (c) `pass_rate` within 1 task of (a). **P8:** arm (c) median `out_tps` on the speed probe is lower than
  (a) by no more than 15% (drafting is a speed feature; turning part of it off should cost speed, not quality).
- **Limit stated up front:** the coding bank may not loop at all in any arm (one loop in seven agent sessions so
  far), in which case this sweep measures the cost of each setting and says nothing about whether it cures loops. A
  cure needs a task that loops reliably; the looped red-team task rerun is the candidate, and that is the red-team
  session's call.
