# Local AI for a small firm - the published research record

I'm Alastair McDermott. I help professional firms adopt AI. Since July 2026 I've been testing what one small
computer in my office can do with the kind of work those firms do, and comparing it with cloud AI.

This is the published research record: every test, every result and every correction. What I can't publish, and
why, is listed in [WITHHELD.md](WITHHELD.md). The short, plain-English version is at
**[humanspark.ai/local-ai](https://humanspark.ai/local-ai/)**.

## The short answer

- **It does these well, today:** answering questions from your own documents, transcribing calls, keeping an AI
  assistant's notes up to date overnight, and everyday coding fixes. There's no charge per use, and the work stays in
  the building.
- **The cloud still does these better:** client-ready drafts, where the best cloud model won almost every blind
  comparison ([E197](results/e197-results.md)). On ten large software changes the local model solved nine,
  against ten for Claude ([E204](results/e204-results.md)). The five of ten I published earlier had been cut short by my
  own limit on how much the model could write.
- **Either way,** a person checks the result before it goes to a client.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/charts/coding-by-difficulty-dark.svg">
  <img src="assets/charts/coding-by-difficulty-light.svg" alt="Coding tasks solved and median minutes per task: this office machine against Claude Sonnet and Claude Opus at three levels of difficulty" width="720">
</picture>

## The biggest lesson

**The software a model runs on, and how it's set up, changed my results as much as choosing a different model**
([F214](FINDINGS.md#f214)).

- The same model answered a question about a long document in 17 seconds on one engine and 62 on another
  ([E203](results/e203-results.md)); another model wrote code 3.2 times faster on its best engine ([F180](FINDINGS.md#f180)).
- Switching on one setting cut a hard coding test from 5.6 hours to 1.4 hours, with the same model
  ([F209](FINDINGS.md#f209)).
- A cloud host that left a model's thinking switched off made it look much worse than it is: 17 of 24 document
  questions against 23 of 24 with thinking on ([F211](FINDINGS.md#f211)).

So choose the model and the engine together, and check the default settings before you trust a score.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="assets/charts/engine-speed-dark.svg">
  <img src="assets/charts/engine-speed-light.svg" alt="The same model, Qwen4 35B, on two engines: seconds to a full answer on Halogen against llama.cpp" width="720">
</picture>

More charts, each with its data as CSV: [assets/charts](assets/charts/README.md).

## Where to go next

| If you... | Start with |
|---|---|
| run a business and want the verdict | [humanspark.ai/local-ai](https://humanspark.ai/local-ai/), then [what works, by job](capabilities/README.md) |
| want what five months of testing taught | [Lessons](lessons/README.md) (one plain page per lesson) |
| are setting a machine up | [Engines](capabilities/engines.md) and [the production setup](#what-production-runs-now) |
| want to check a number | [Claims](claims.md), then [check one number yourself](#check-one-number-yourself) |
| want the full research record | [Findings](FINDINGS.md), [experiments](results/README.md), [glossary](GLOSSARY.md) |

## How to read a result

Every claim carries one status (each finding states its own status in its first lines):

| Status | Meaning |
|---|---|
| Current | True of the setup I run now |
| Qualified | Still true, with a limit a later test found |
| Superseded | Replaced by a later result, which is linked |
| Withdrawn | Shown to be wrong, and kept for the record |
| Historical | True of an earlier setup I no longer run |
| Open | Interim, or not settled yet |

### What production runs now

| Job | Engine | Model or voice | Since | Why |
|---|---|---|---|---|
| Language model | Halogen 0.18.23 | Qwen3.8-Flash-Next, community template, effort `low` | 13 Nov 2026 | Same 8 of 10 coding fixes as maximum effort, at 5.8 against 19.1 minutes a fix ([E159](results/e159-results.md)). On the eight corrected everyday tests it matched or beat maximum effort on seven, and missed one more question on the 26-item document pack, 25 against 26 ([E160](results/e160-results.md), [E165](results/e165-results.md)) |
| Speech to text | whisper.cpp | Whisper large-v3-turbo with voice detection and host tagging | 18 Jul 2026 | [F44](FINDINGS.md#f44), [F45](FINDINGS.md#f45), [F46](FINDINGS.md#f46) |
| Text to speech | Chatterbox | Cloned British voices; Kokoro as fallback | 1 Aug 2026 | [F56](FINDINGS.md#f56), [VOICES.md](VOICES.md) |

The machine is a GMKtec EVO-X2 with an AMD Ryzen AI Max+ 395 and 128 GB of memory. It draws 81 to 87 W while
writing ([F180](FINDINGS.md#f180)). Measured July to 7 December 2026.

## Current release: r6.16 (findings through 7 December 2026)

r6.16 brings the large-changes claim in line with its evidence: production solved 9 of 10 hard code changes against 10 for Claude, and the earlier 5 of 10 is superseded. It corrects one CIRU coding result that our own bench window cut short, makes every chart plainer with a subtitle and a direction cue, and rewords two engine cards.

- **Every claim carries a status and dates.** 27 current, 17 qualified, 18 historical and 5 superseded; [claims.md](claims.md) lists each, and [GLOSSARY.md](GLOSSARY.md#claim-status) explains the terms.
- **Not everything is here.** Verbose server logs, internal design documents and files with private content are withheld, among them the per-task records of the coding tests, which quote private repositories. [WITHHELD.md](WITHHELD.md) lists each with the reason.

Full detail: [release notes](RELEASE-NOTES.md).

## Check one number yourself

The drafting comparison (E162), as published in release r5.18. It needs Python 3 and nothing else, and it takes a
few seconds.

    git clone https://github.com/HumanSpark/Local-AI && cd Local-AI
    git checkout r5.18
    python3 tools/score_e162.py
    git diff --exit-code results/e162/score.json && echo "score.json reproduced"

The last line prints `score.json reproduced`. That shows the published drafting scores come straight from the saved
judge decisions.

## What's here and what isn't

Some coding tests use my private projects, so only their summaries are public. Verbose logs and internal working
files are left out too. [WITHHELD.md](WITHHELD.md) lists each with the reason. Snapshots from July 2026 are kept for
the record under [Archive](#archive).

## Archive

July 2026 snapshots, kept as they were: [the July report](integrated-technical-results-v2.md),
[model survey](model-survey.md), [capability probes](capability-probes.md), [evaluation pilot](eval-pilot.md),
[bring-up log](PHASE-A-LOG.md).

[Licence](LICENSE) (CC BY 4.0) · [Citation](CITATION.cff)
