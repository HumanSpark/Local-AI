# CIRU engine runs: the settings each one used (E185 to E193)

Compiled 2026-12-08 from the server logs, raw records, harness code and model folders of each run. Nothing here is
from memory: every value names the file and line it was read from, and anything the records do not hold is listed
under "Not recorded".

## In plain English

- Every CIRU run served a 4-bit copy of the model with a small "drafter" model guessing 7 tokens ahead. Working
  memory was 16-bit, except the two v1.7.1 runs that tested the new 8-bit memory.
- The server's own default was to sample (temperature 1.0), but **none of our tests used that default**. Each test
  sent its own temperature: 0 (always pick the most likely token) for coding, memory and speed, and 0.2 for tool use.
  So the coding results on Tess-4.5, Inkling-2-Mini and Unbound v3 are "most likely token" results, not the model
  card's recommended sampling.
- The coding tests sent no reply limit, so the only limit was the room left in the context (131,072 tokens minus the
  conversation so far). **No coding reply was cut by a limit in E186, E187, E188 or E189.**
- The memory test has a 16,384-token reply limit and it did cut 1 or 2 of 50 replies in five of the seven arms that
  ran it. These were already reported as empty answers in each results file.
- One thing found while checking: three E187 coding tasks ended when the engine was stopped for a GPU pause, not when
  the model finished. One of them is E187's single coding failure. See "Cuts that were not the reply limit".

## Table 1 - engine and model settings, one row per run

All ten launches used `--mode single --seqs 1 --tools` (one request at a time). "Banner" is line 2 of each server log.
"Startup args" is the `non-default args` line, line 16 of each server log.

| Experiment (arm) | Model and exact folder | CIRU version | Weights | KV cache precision | Draft model and method | Prefix caching | Context |
|---|---|---|---|---|---|---|---|
| E185 (TC) Tess-4.5 quick test | Tess-4.5-26B-A3B, `/opt/models/staging/tess-4.5-ciru` | v1.4.0 | NVFP4 4-bit checkpoint, original weights (no fitted banks) | 16-bit (engine default) | DSpark, 7 tokens, greedy drafts | off | 65,536 |
| E185 (IO) reference arm | Inkling-2-Mini, `/opt/models/staging/inkling-2-mini-ciru` | v1.4.0 | NVFP4 4-bit checkpoint, original weights (no fitted banks) | 16-bit (engine default) | DSpark, 7 tokens, greedy drafts | off | 65,536 |
| E186 (TF) | Tess-4.5-26B-A3B, `/opt/models/staging/tess-4.5-ciru` | v1.6.0 | NVFP4 4-bit checkpoint + fitted Coda C1 banks, layers 20-23 | 16-bit (engine default) | DSpark, 7 tokens, greedy drafts | off | 131,072 |
| E186 (IF) | Inkling-2-Mini, `/opt/models/staging/inkling-2-mini-ciru-v16` | v1.6.0 | NVFP4 4-bit checkpoint + fitted Coda C1 banks, layers 20-23 | 16-bit (engine default) | DSpark, 7 tokens, greedy drafts | off | 131,072 |
| E187 (UV) | Inkling-2-Mini Unbound v3, `/opt/models/staging/inkling-unbound-v3-halo` | v1.7.0 | NVFP4 4-bit checkpoint + fitted Coda C1 v3 banks, layers 20-23 | 16-bit (engine default) | DSpark, 7 tokens, greedy drafts | off | 131,072 |
| E188 (UV) hard coding bank | Inkling-2-Mini Unbound v3, `/opt/models/staging/inkling-unbound-v3-halo` | v1.7.0 | as E187 | 16-bit (engine default) | DSpark, 7 tokens, greedy drafts | **off** | 131,072 |
| E189 (UP) the same, caching on | Inkling-2-Mini Unbound v3, `/opt/models/staging/inkling-unbound-v3-halo` | v1.7.0 | as E187 | 16-bit (engine default) | DSpark, 7 tokens, greedy drafts | **on** (`--prefix-cache`) | 131,072 |
| E191 (I17) did not start | Inkling-2-Mini, `/opt/models/staging/inkling-2-mini-ciru-v16` | v1.7.1 code (banner prints v1.7.0) | as E186 IF | 8-bit (`int8_per_token_head`, v1.7.1 default) | DSpark, 7 tokens, greedy drafts | off | 131,072 |
| E192 (I17B) | Inkling-2-Mini, `/opt/models/staging/inkling-2-mini-ciru-v16` | v1.7.1 code (banner prints v1.7.0) | as E186 IF | 16-bit (`--kv-bf16`) | DSpark, 7 tokens, greedy drafts | off | 131,072 |
| E193 (I17D) | Inkling-2-Mini, `/opt/models/staging/inkling-2-mini-ciru-v16` | v1.7.1 code (banner prints v1.7.0) | as E186 IF | 8-bit (`int8_per_token_head`); the drafter's own KV is 16-bit | DFlash 2 (`/opt/models/staging/inkling-2-mini-dflash2`), 7 tokens, probabilistic drafts | off | 131,072 |

"Greedy drafts" and "probabilistic drafts" describe how the DRAFTER proposes tokens (`draft_sample_method`). They say
nothing about how the main model samples; that is Table 2.

### Sources for Table 1, cell by cell

**Model folder, context, prefix caching, draft method** - the startup args line of each server log (line 16):

| Arm | Server log | `model` | `max_model_len` | `enable_prefix_caching` | `speculative_config` |
|---|---|---|---|---|---|
| E185 TC | `results/e185/raw/TC.serverlog:16` | `/opt/models/staging/tess-4.5-ciru` | 65536 | False | `{'method': 'dspark', 'num_speculative_tokens': 7, 'draft_sample_method': 'greedy'}` |
| E185 IO | `results/e185/raw/IO.serverlog:16` | `/opt/models/staging/inkling-2-mini-ciru` | 65536 | False | same |
| E186 TF | `results/e186/raw/TF.serverlog:16` | `/opt/models/staging/tess-4.5-ciru` | 131072 | False | same |
| E186 IF | `results/e186/raw/IF.serverlog:16` | `/opt/models/staging/inkling-2-mini-ciru-v16` | 131072 | False | same |
| E187 UV | `results/e187/raw/UV.serverlog:16` | `/opt/models/staging/inkling-unbound-v3-halo` | 131072 | False | same |
| E188 UV | `results/e188/raw/UV.serverlog:16` | `/opt/models/staging/inkling-unbound-v3-halo` | 131072 | False | same |
| E189 UP | `results/e189/raw/UP.serverlog:16` | `/opt/models/staging/inkling-unbound-v3-halo` | 131072 | **True** | same |
| E191 I17 | `results/e191/raw/I17.serverlog:16` | `/opt/models/staging/inkling-2-mini-ciru-v16` | 131072 | False | same |
| E192 I17B | `results/e192/raw/I17B.serverlog:16` | `/opt/models/staging/inkling-2-mini-ciru-v16` | 131072 | False | same |
| E193 I17D | `results/e193/raw/I17D.serverlog:16` | `/opt/models/staging/inkling-2-mini-ciru-v16` | 131072 | False | `{'method': 'dflash', 'model': '/opt/models/staging/inkling-2-mini-dflash2', 'num_speculative_tokens': 7, 'draft_sample_method': 'probabilistic', 'attention_backend': 'TRITON_ATTN', 'kv_cache_dtype': 'bfloat16'}` |

The launch lines that produced these are in `tools/run_e154_arms.sh` (arms `IC|TC|IO`, `TF|IF`, `UV`, `I17`, `I17B`,
`I17D`, `UP`; lines 396-420 on 2026-12-08). E189 prefix caching is also seen working: `results/e189/raw/UP.serverlog`
prints "Prefix cache hit rate" readings from line 158 on (37.4% at the first, above 90% within 90 seconds).

**CIRU version** - the banner, line 2 of each server log:

- E185 TC and IO: "Starting Inkling 2 Mini CIRU Halo Agent v1.4.0, mode=single context=65536 sequences=1 KV memory=24576 MiB".
- E186 TF and IF: "... v1.6.0, mode=single context=131072 sequences=1 KV memory=20992 MiB".
- E187, E188 UV and E189 UP: "... v1.7.0, mode=single context=131072 sequences=1 KV memory=20992 MiB".
- E191, E192, E193: the banner prints "v1.7.0" although the code is v1.7.1. `results/e191-results.md:29-30`: "The
  runtime's code is v1.7.1: `hip_runtime.py` and `dspark.py` in /home/bench/ciru-e191 are byte-identical (cmp)
  to the v1.7.1 overlay. The launcher banner still prints "v1.7.0"." The v1.7.1-only 8-bit KV line appears in these
  logs and in no earlier one (below).
- All ten logs print the underlying engine as vLLM "version 0.34.0" (line 12).

**Weights**

- `config.json` in `/opt/models/staging/inkling-2-mini-ciru` (which `inkling-2-mini-ciru-v16` links to) and in
  `/opt/models/staging/inkling-unbound-v3-halo`: `"quantization_config": {"quant_method": "modelopt", "quant_algo":
  "NVFP4"}`, `text_config.torch_dtype` "bfloat16". Main file `model-00001-of-00001.safetensors`, 19,526,019,168 bytes
  in both folders.
- Tess-4.5: the folder was archived off the bench host on 2026-12-05 (`manifests/ARCHIVE-INDEX.md:21`), so its
  `config.json` was not re-read today. `manifests/MANIFEST.md:2215-2218` records the same main-file size
  (19,526,019,168 bytes) and "`config.json` differs from the Inkling pack only by `"dtype": "bfloat16"`".
- Each server log reports `'dtype': 'bfloat16'` in the startup args and lists the attention, embedding and output
  layers as "linear | 50 | unquantized [w=bfloat16]" (for example `results/e186/raw/IF.serverlog:61`). So the 4-bit
  part is the expert (feed-forward) layers; the rest is 16-bit.
- Fitted banks: "Inkling ROCm layer 20: pre-tiled coda C1 W13/W2" and the same for layers 21 to 23 appear at lines
  50-53 of the E186, E187, E188, E189 and E192 server logs (51-54 in E191 and E193). They do not appear in either
  E185 log: E185 launched both arms with `--original-weights` (`tools/run_e154_arms.sh`, arm `IC|TC|IO`;
  `results/e185-results.md:7`).

**KV cache precision**

- E185 to E189: no `kv_cache_dtype` in the startup args; the engine config line reads `kv_cache_dtype=auto` with
  `dtype=torch.bfloat16` (for example `results/e186/raw/IF.serverlog:38`). "Auto" means the model's own precision,
  which is 16-bit here. The pool size matches the explicit 16-bit run: 20,992 MiB in E186 to E189 and in E192.
- E191 I17: startup args `'kv_cache_dtype': 'int8_per_token_head'`; `results/e191/raw/I17.serverlog:22`: "Using
  int8_per_token_head data type to store kv cache." The engine then crashed during start-up
  (`results/e191-results.md:23-26`); no request was answered.
- E192 I17B: startup args `'kv_cache_dtype': 'bfloat16'` (`results/e192/raw/I17B.serverlog:16`), from `--kv-bf16`.
- E193 I17D: startup args `'kv_cache_dtype': 'int8_per_token_head'` and line 22 as E191; the drafter's own entry
  carries `'kv_cache_dtype': 'bfloat16'`. Pool 12,348 MiB, 176,882 tokens (`results/e193/raw/I17D.serverlog:2` and
  `:83`) against 20,992 MiB, 206,863 tokens for 16-bit (`results/e186/raw/IF.serverlog:2` and `:84`).

## Table 2 - sampling and reply limit actually in force, by test

The server default and what each test sent are different things, so they are shown separately. A value sent in the
request replaces the server default for that request.

**Server default (all nine arms that started):** temperature 1.0, sampled. Each server log carries the line "Default
vLLM sampling parameters have been overridden by the model's `generation_config.json`: `{'temperature': 1.0}`"
(`TC.serverlog:110`, `IO.serverlog:110`, `TF.serverlog:115`, `IF.serverlog:115`, E187 `UV.serverlog:114`, E188
`UV.serverlog:114`, `UP.serverlog:114`, `I17B.serverlog:114`, `I17D.serverlog:111`). The file itself, in all three
model folders still on the host: `{"do_sample": true, "temperature": 1.0, "eos_token_id": 200006, "pad_token_id":
199999}`. It sets no reply limit.

| Test | Ran in | Sampling the test sent | Reply limit the test sent | Source |
|---|---|---|---|---|
| Coding bank (E154 everyday set in E186, E187; E156 hard set in E188, E189) | E186 TF, IF; E187 UV; E188 UV; E189 UP | **temperature 0.0, top_p 1.0 (greedy)** | **none**; the engine then allows context minus prompt, that is 131,072 minus the conversation so far | below |
| Memory jobs (E170b, 50 tasks) | E185 TC, IO; E186 TF, IF; E187 UV; E192 I17B; E193 I17D | temperature 0 (greedy) | 16,384 tokens | `tools/run_e170.py:78-79` and `:239` (default, the runner passes no other value); `results/e186-prereg.md:47` |
| Tool use (E33 suite, 36 tasks, 3 runs each) | E186 TF, IF; E187 UV; E192 I17B; E193 I17D | temperature 0.2 (sampled); nothing else | 32,768 tokens | `tools/tooluse_harness_v2.py:301`; each `raw/<arm>/tooluse.json` records `"sampling": null, "max_tokens": 32768`; `results/e186-prereg.md:50` |
| Speed | all nine arms that started | temperature 0 (greedy) | 256 tokens (8K and 32K prompts), 512 (long-answer prompt); fixed-length by design | `tools/e163_speed.py:53-54`; `max_tokens` on every request in `raw/<arm>/speed.json` |

**How we know the coding bank ran greedy, when the runner named no sampling for these arms.** Three steps, all from
code as it stood when the runs happened (commit `b6df760c`, 2026-11-29 20:49Z, the last before E186 started):

1. `tools/run_e154_arms.sh` `sampling()` had no entry for TF, IF, UV or UP, so it printed nothing, and the runner
   passed `--sampling ""` to the harness (line 457 at that commit).
2. `tools/coding_harness.py` (version 2026-11-19.1, the version stamped in every E186-E189 record) treats an empty
   `--sampling` as none (`sampling=json.loads(args.sampling) if args.sampling else None`, line 1414) and its help text
   says "(default: greedy)".
3. With no sampling the harness does not leave the temperature out. It sends one: `kwargs = {"temperature": 0.0,
   "top_p": 1.0}` (line 917 at that commit). So the server's temperature 1.0 default never applied to a coding turn.

This confirms the earlier statement that the CIRU coding arms ran greedy (E186 to E189), and corrects the idea that
"the harness sent no temperature, so the server default applied". The current runner refuses such an arm
(`tools/run_e154_arms.sh`, `run_bank`, comment: "E186-E189's CIRU coding arms ran greedy against cards that say 1.0").

**How we know the coding bank sent no reply limit.** At commit `b6df760c` `arm_args()` had one case only (arm TL), so
no `--extra-body` reached these arms; the harness request holds only temperature and top_p. `E154_MAX_TOKENS` first
appears in commit `531d1fef` (2026-12-06 23:06Z), after all of these runs. With no `max_tokens` in the request the
engine computes `model_max_tokens = max_model_len - input_length` and takes the smallest of that, the generation
config's `max_tokens` (none) and the platform limit (unlimited)
(`/home/bench/ciru-e187/prefix/vllm-src/vllm/entrypoints/serve/utils/api_utils.py:234-268`;
`vllm/platforms/interface.py:230-231`).

## Did the reply limit cut any reply?

| Experiment (arm) | Coding bank | Memory jobs (16,384 limit) | Tool use (32,768 limit) |
|---|---|---|---|
| E185 TC | not run | 0 of 50 cut | not run |
| E185 IO | not run | **2 of 50 cut** (X12, X28) | not run |
| E186 TF | **0 cut**: 346 model turns, 334 `tool_calls`, 12 `stop` | **1 of 50 cut** (X12) | not recorded |
| E186 IF | **0 cut**: 399 turns, 386 `tool_calls`, 13 `stop` | **2 of 50 cut** (X12, U11) | not recorded |
| E187 UV | **0 cut by the limit**: 261 turns, 246 `tool_calls`, 12 `stop`, 3 `abort` (see below) | 0 of 50 cut | not recorded |
| E188 UV | **0 cut by the limit**: 10 scored tasks, 496 turns, 489 `tool_calls`, 7 `stop`. Six set-aside attempts: 141 turns, 135 `tool_calls`, 6 `abort` | not run | not run |
| E189 UP | **0 cut by the limit**: 10 scored tasks, 544 turns, 535 `tool_calls`, 9 `stop`. One set-aside attempt: 39 turns, 38 `tool_calls`, 1 `abort` | not run | not run |
| E192 I17B | not run | **2 of 50 cut** (X12, U11) | not recorded |
| E193 I17D | not run | **2 of 50 cut** (X12, X28) | not recorded |

Sources:

- Coding: counted today from the `finish_reason` of every `model_response` entry in
  `results/<exp>/transcripts/<arm>/*.json`. No entry in any of the five arms has `finish_reason` "length". The raw
  records agree: `length_stops` is 0 in all 15 + 15 (E186), 15 (E187), 16 (E188, including six set-aside attempts) and
  11 (E189, including one) records under `results/<exp>/raw/<arm>/`. `length_stops` is written by
  `tools/strip_task_transcripts.py:41` as the count of "length" finish reasons in the transcript.
- Memory: `finish_reason` per task in `results/<exp>/memory/out-<arm>.json`; each cut reply shows
  `usage.completion_tokens` 16384. Already reported: `results/e185-results.md:32`, `results/e186-results.md:23` and
  `:40`.
- Tool use: `tooluse.json` keeps the calls and final text of each run but not the `finish_reason`.
- Speed requests are fixed-length on purpose (256 or 512 tokens) and mostly end with "length"; that is the test
  design, not a cut answer.

### Cuts that were not the reply limit

- **E187 UV, three coding tasks ended on an engine `abort`, recorded as "model-done".** Tasks 8
  (`sparkforge-121daf792`, final turn 9, 91 s, scored **fail**), 10 (`voxmachina-60db2a2bb`, turn 15, scored pass) and
  14 (`workstation-dotfiles-029bb774d`, turn 13, scored pass). In each transcript the last `model_response` has
  `finish_reason` "abort" and is followed by "Model indicated completion". The run was paused three times for GPU
  renders: task 7 finished at 10:29:29Z and the window closed at 10:30:59Z (`results/e187/raw/window.log:153`,
  `:159-160`), 91 seconds apart, which is task 8's whole run time. On each resume the three were logged "already done,
  skipped" (`window.log:214`, `:279`, `:349`). This is the pause bug described in `results/e188-results.md` ("a
  mid-task pause stopped the engine mid-answer and the harness recorded it as `model-done` (a false result)"), which
  E188 fixed for itself with a rerun rule. E187 was not rerun. `results/e187-results.md:63-65` says "no task was cut
  off", and its summary reads the failure as the model giving up after 91 seconds. On this evidence E187's coding
  score of 14 of 15 contains one failure that was a stopped engine, and two passes whose task times are short for
  the same reason.
- **E188 and E189 `abort` turns** are all in attempts that were set aside (`*.interrupted-*.json`) and rerun; no
  scored record contains one.
- **E189, one task refused for context, not for reply length:** `sparkforge-ccf81588b` reached 131,798 tokens at turn
  73 and the server refused the request (context 131,072); recorded as `model-error`
  (`results/e189-results.md:46-49`).

## Where this differs from what we have written elsewhere

1. **Coding ran greedy, the model card says 1.0.** E186 to E189 coding figures (and findings F207 to F209 that rest
   on them) are temperature-0 results. `docs/JULIET.md:107` already notes "F207-F209 rest on greedy CIRU runs".
2. **`results/e189-results.md:49` says "sampling differs run to run"** to explain a task taking a longer path. The
   request was temperature 0, so sampling was not the cause; the records do not say what was.
3. **E187 "coding 14 of 15" and "gave up after 91 seconds"** (`results/e187-results.md:16-19`, repeated in F207:
   "Its one coding miss was a quick wrong fix"): that task was stopped by a GPU pause (above).
4. **E186 "No length stops ... in either arm"** (`results/e186-results.md:56`) holds for coding. The memory jobs in
   the same run did hit their 16,384 limit (1 and 2 of 50), as that file's own table shows.

## Sources

- Server logs: `results/e185/raw/{TC,IO}.serverlog`, `results/e186/raw/{TF,IF}.serverlog`,
  `results/e187/raw/UV.serverlog`, `results/e188/raw/UV.serverlog`, `results/e189/raw/UP.serverlog`,
  `results/e191/raw/I17.serverlog`, `results/e192/raw/I17B.serverlog`, `results/e193/raw/I17D.serverlog`.
- Raw records: `results/e18{6,7,8,9}/raw/<arm>/*.json` (coding, speed, tool use), `results/e1{85,86,87,92,93}/memory/out-<arm>.json`.
- Transcripts: `results/e18{6,7,8,9}/transcripts/<arm>/*.json`. These are kept on the bench host and are not in git
  (`.gitignore:132`); the `length_stops` and `transcript_sha256` fields in the tracked records are their summary.
- Run logs: `results/e187/raw/window.log`.
- Results and plans: `results/e185-results.md` to `results/e193-results.md`, `results/e186-prereg.md`.
- Harness code: `tools/run_e154_arms.sh`, `tools/coding_harness.py`, `tools/run_e170.py`,
  `tools/tooluse_harness_v2.py`, `tools/e163_speed.py`, `tools/strip_task_transcripts.py`; historical state read
  with `git show b6df760c:<file>`; `git log -S E154_MAX_TOKENS -- tools/run_e154_arms.sh` gives `531d1fef`.
- Model folders on the bench host: `/opt/models/staging/inkling-2-mini-ciru`, `inkling-2-mini-ciru-v16`,
  `inkling-unbound-v3-halo`, `inkling-2-mini-dflash2` (`config.json`, `generation_config.json`).
- Provenance: `manifests/MANIFEST.md` (E185, E186, E187, E191, E193 entries), `manifests/ARCHIVE-INDEX.md:21`.
- Engine code: `/home/bench/ciru-e187/prefix/vllm-src/vllm/entrypoints/serve/utils/api_utils.py`,
  `/home/bench/ciru-e187/prefix/scripts/serve.sh`.

## Not recorded

- **The request as the server received it.** The server logs carry no per-request parameters, and the coding records
  of this date have no "stack" block (added in harness 2026-12-07.1, commit `3e9cf80f`). Coding sampling and the
  missing reply limit are therefore established from the harness code at the commit in use, not from a logged
  request.
- **Tool-use finish reasons.** Whether any tool-use reply reached its 32,768 limit cannot be told from `tooluse.json`.
- **Tess-4.5 `config.json` and `generation_config.json` as files.** The folder is archived; the quantisation is from
  the manifest note and the sampling default from the Tess server logs' own line.
- **Thinking setting sent by the coding harness.** Not examined here.
- **Exact bit layout of the fitted Coda C1 banks** ("W13/W2" in the logs). Reported as the log prints it.
- **E191:** no sampling, reply limit or test result exists; the engine did not start (three attempts).
- **Largest single coding reply** against its limit: not computed per turn. The limit was never reached (no "length").
