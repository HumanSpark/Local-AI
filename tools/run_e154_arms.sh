#!/usr/bin/env bash
# File: tools/run_e154_arms.sh
# Purpose: Run E154 arms over the 15-task bank - Sonnet via OpenRouter under the $25 ledger, local engines in an idle window.
# Project: sparkbench | Date: 2026-11-04
#
# Overview: Splits results/e154/bank.jsonl into one task file per line, then for each arm runs
# tools/coding_harness.py --task on every task in bank order and writes results/e154/raw/<arm>/<task>.json.
# Arm S (anthropic/claude-sonnet-5.5) needs no GPU: OpenRouter key from the vault by exit code, provider pinned to
# Anthropic, thinking on, prompt cache on, CostLedger ceiling $25 (a BudgetExceeded stops the arm, it is not retried).
# Local arms H Q T27 TL open ONE idle window (relay_bench_window.sh idle-down), start each engine on 127.0.0.1:8154,
# wait for /v1/models, run the bank, stop the engine; the EXIT trap restores and VERIFIES the relay. After each arm the
# raw directory is stripped (full copies to gitignored ../transcripts/<arm>), committed and pushed (bank both sides). Prereg: results/e154-prereg.md (written before any arm).
#
# E156 (2026-11-05): arm O = Opus 5.5 (same route and body as S, own ledger); env E154_ISOLATE=podman runs every
# task in the harness's isolation container (F182); E154_TASK_TIMEOUT sets the per-task budget (default 1200 s);
# E154_LEDGER_DIR holds the cloud ledgers. All default to E154's behaviour, which the capability index relies on.
#
# E158 (2026-11-06): newer local candidates on the frozen E156 bank - OR35 Ornith-1.5-35B-A3B Q8_0, OR122 Ornith-1.5-122B
# Q5_K_M, TS45 Tess-4.5-27B Q8_0 + its MTP draft head, TS4 Tess-4-35B-A3B Q8_0 (no speculation: the card's draft-mtp
# runtime is a fork), all on upstream llama.cpp e14a779; RA Raon-1-mini Q8_0 on KRAFTON's fork fb89566 (arch raon1 is
# not upstream). Card sampling. After ready, GPU memory in use is logged as the offload evidence.
#
# E155 (2026-11-07): quality-ceiling arms on the frozen E156 bank, upstream llama.cpp cf659f2 - GL GLM-5.3-Flash
# UD-IQ2_XXS (94.9 GiB) and DC DeepSeek-V4.1-Flash-1017 ISTA Coder IQ2_XXS (67.2 GiB resident + a 103 GiB Engram table
# read from disk, card reasoning effort 50). Card sampling; prereg results/e155-prereg.md.
#
# E159 (2026-11-12): Flash-Next reasoning-effort sweep on the frozen E156 bank, production's Halogen image. HX HM HL =
# stock template at xhigh / medium / low sent per request; HF HFL = froggeric's fixed template v22.5 (pinned,
# var/e159/froggeric/chat_template.jinja, mounted over the stock one) at its default (medium) / low. Prereg
# results/e159-prereg.md. E154_DEADLINE (epoch s) stops starting new tasks after the owner's window ends.
#
# E163 (2026-11-16): AMD HRX Loom vs production Halogen vs llama.cpp on Flash-Next. LM = loom-serve (hrx-loom 0.2.0.dev0,
# hrx-system 314238a) on the loom-fun package over our unsloth UD-Q4_K_XL GGUF + MTP Q8_0 (rev 766911a); LC = upstream
# llama.cpp 9fba51d on the same GGUF with the same MTP draft (speed only); HS = production's Halogen image, own
# checkpoint, STOCK template (Loom's chat program renders the stock framing), effort low per request. LM and HS run
# tools/e163_speed.py then the E160 suites at low; LC runs the speed block only. E163_SMOKE=1 runs tools/e163_smoke.py
# (unscored) instead. Prereg results/e163-prereg.md.
#
# E165 (2026-11-17, test audit re-run): E154_KW_SUITES picks which E160 suites run_kw_suite runs (default all eight),
# E154_TU_PREFIX the tool-use label prefix (default e160, so E160's files are not overwritten by a re-run), E163_SKIP_SPEED=1
# skips the E163 speed block, E154_TAG the banking commit's scope. Defaults reproduce E154-E163 exactly.
#
# E167 (2026-11-18, harder coding bank): arm GS = openai/gpt-6.1-sol on OpenRouter, provider pinned to OpenAI, provider
# default reasoning (as E162), temperature 1.0, no --prompt-cache (OpenAI caches automatically; the flag adds Anthropic
# cache_control), own ledger, hard ceiling E154_GS_CEILING (default 5, owner 2026-11-18). Arm NM = Nemotron-3.5-Super
# 120B-A12B UD-Q4_K_XL on upstream llama.cpp 5297534 (2026-11-18), card sampling, -c 131072 (E166 and E167).
#
# E176 A2 (2026-11-25): arm LGN = LG with chat_template_kwargs enable_thinking=false per request (owner: tune Ling).
# E179 (2026-11-25): E154_HTR_IMG picks the HTR image (default the E177 v0.2.4 digest).
# E176 (2026-11-24): arm LG = Ling-3.2-air (inclusionAI, 124B-A5.5B, bailingmoe3) bartowski Q3_K_M on upstream llama.cpp
# ae6a7ad2c (2026-11-24), card sampling (temperature 1.0, top_p 0.95, top_k 20), thinking = template default (on),
# -c 131072, -np omitted (E89). Prereg results/e176-prereg.md.
#
# E177 (2026-11-24): arm HT = Qwen3.8 Flash-Next in HTR (Halo Trellis) Htr5Core @ v0.2.4 on the pinned vllm-htr image
# (rootless podman, card hardening, keep-id), --max-model-len 131072, 8 GiB BF16 KV, MTP3, card sampling; tool choice and
# reasoning parser come from the image's own server-argv. Its ~70 GiB load is over the F193 line: the page cache for the
# model and container storage is evicted before start and every 20 s until ready (E177 showed 74 GiB of cache at load).
#
# Usage: tools/run_e154_arms.sh [--dry-run] ARM [ARM ...]    ARM in S O H Q QN T27 TL OR35 OR122 TS45 TS4 RA GL DC HX HM HL HF HFL

set -u
REPO=/home/bench/sparkbench
WINDOW=/usr/local/sbin/relay_bench_window.sh
M=/opt/models/staging
ENG=$REPO/var/engines
# Overridable so tools/capability_index.sh reuses this runner on its own month directory and bank.
RAW=${E154_RAW:-$REPO/results/e154/raw}
BANK=${E154_BANK:-$REPO/results/e154/bank.jsonl}
NOBANK=${E154_NOBANK:-0}   # 1 = caller commits (the secret gate blocks raw transcripts; see tools/strip_task_transcripts.py)
LOG=$RAW/window.log
TASKDIR=${E154_TASKDIR:-$REPO/var/e154-tasks}
PORT=8154
URL=http://127.0.0.1:$PORT
HALO=$M/halogen-qwen3.8-flash-next-v2
HALO_IMAGE=ghcr.io/peonist-ai/halogen-flash-server@sha256:b53c96edc042b1d9570cda2771c5002527f94d6aca0c8704a4475aa621d355ff
# E190 (results/e190-prereg.md): H21 = HS on Halogen 0.21.0 (draft head drafter-r2-ht4 beside the v2 checkpoint), speed only
HALO_IMAGE22=ghcr.io/peonist-ai/halogen-flash-server@sha256:6755f53f81ef9192284936a796147fa21b33c66e7b159e4092a3a42bcef42f2e  # E203, gate-cleared 6 Dec 13:50Z
HALO_IMAGE223=ghcr.io/peonist-ai/halogen-flash-server@sha256:ef5f63e9622be3e2a2c710173af2d6915ee7d8e6a466f5ded8e73fbaffcb430f  # 0.22.3, gate-cleared 7 Dec 16:45Z (E213, upgrade gate)
HALO_IMAGE224=ghcr.io/peonist-ai/halogen-flash-server@sha256:c91a93e828ea74f319bb2cab0906e50f9dc757508bb3fb88c2efaf67fc766090  # 0.22.4, gate-cleared 8 Dec (results/halogen-0.22.4)
HALO_Q4=/opt/models/staging/halogen-qwen4-35b-a3b-ht4/qwen4-35b-a3b-ht4.hgn   # E203: lookup table + draft head beside it
HALO_IMAGE21=ghcr.io/peonist-ai/halogen-flash-server@sha256:382e8296ff68fcd7deda7847a3bf4b55882d31041bec6bfb2dffe4ea9bb90de6
LLAMA=$REPO/llama.cpp/wt/5851a8e/build/bin/llama-server
CODER=$M/Qwen3-Coder-30B-A3B-Instruct-Q4_K_M.gguf
CODER_NEXT=$M/Qwen3-Coder-Next-Q4_K_M.gguf   # arm QN, prereg amendment 4
LLAMA_NEW=$REPO/llama.cpp/wt/e14a779/build/bin/llama-server   # E158, upstream 2026-11-06
LLAMA_RAON=$REPO/llama.cpp/wt/raon-fb89566/build/bin/llama-server   # E158 arm RA, KRAFTON fork
LLAMA_E155=$REPO/llama.cpp/wt/cf659f2/build/bin/llama-server   # E155, upstream 2026-11-07 (b12183-4)
TALUS=$ENG/talus-v0.1.3/talus-v0.1.3-linux-x86_64-gfx1151
T27_CFG=$REPO/results/e154/talus-27b.json
TL_CFG=$REPO/results/e154/talus-laguna.json
LEDGER_DIR=${E154_LEDGER_DIR:-$REPO/results/e154}
ISOLATE=${E154_ISOLATE:-podman}  # fail closed: 'none' runs agent shell on the host (F182)
TASK_TIMEOUT=${E154_TASK_TIMEOUT:-1200}
DEADLINE=${E154_DEADLINE:-0}   # 0 = none
FROGGERIC=$REPO/var/e159/froggeric/chat_template.jinja
LLAMA_E163=$REPO/llama.cpp/wt/9fba51d/build/bin/llama-server   # E163, upstream 2026-11-16
LOOM_SERVE=/home/bench/loom-e163/sdk/.venv/bin/loom-serve
LOOM_PKG=/home/bench/loom-e163/Qwen3.8-Flash-Next-loom/model.json
# E172 (results/e172-prereg.md): Inkling-2-Mini on llama.cpp 94f3af3d0 (IQ our Q8_0, IM unsloth mainline Q4) and Loom 0.3.0 (IL).
LLAMA_E172=$REPO/var/engines/llama-94f3af3d0/build/bin/llama-server
INK_Q8=/opt/models/staging/inkling-2-mini/Inkling-2-Mini-Q8_0.gguf
INK_UQ4=/opt/models/staging/inkling-2-mini-unsloth/Inkling-2-Mini-UD-Q4_K_XL.gguf_file
LOOM3_SERVE=/home/bench/loom-e172/venv/bin/loom-serve
INK_LOOM_PKG=/opt/models/staging/inkling-2-mini-loom/model.json
# E199 (results/e199-prereg.md): Qwen4 quick tests. QLM = Loom 0.3.0 on loom-fun/Qwen-Qwen4-35B-A3B-loom over our Q4_K_M;
# QAB = OpenUncensored abliterated Q4_K_M (bartowski GGUF) on the E198 llama.cpp. Both compare with Q44.
Q4_LOOM_PKG=/opt/models/staging/qwen4-35b-a3b-loom/model.json
Q4X_LOOM_PKG=${Q4X_LOOM_PKG:-/opt/models/staging/qwen4-35b-a3b-ud-q4kxl-loom/model.json}   # E210: loom-fun/Qwen4-35B-A3B-UD-Q4_K_XL-loom @ c69b59dc (MTP); re-pin test: Q4X_LOOM_PKG=/opt/models/staging/qwen4-35b-a3b-ud-q4kxl-loom-0651/model.json (@06518b8a, 1207 head) with its own E154_RAW
Q4_ABL=/opt/models/staging/OpenUncensored_Qwen4-35B-A3B-Uncensored-Q4_K_M.gguf
# IC (A3): CIRU v1.4.0 launcher installed by its own install.sh into ciru-e172/prefix, venv from pinned local wheels only;
# both bundled prebuilt binaries removed (prefill .so JIT-built from the shipped .hip; stock ROCm 10 ROCr).
CIRU_SERVE=/home/bench/ciru-e172/prefix/serve.sh
INK_CIRU=/opt/models/staging/inkling-2-mini-ciru
# E185 TC: Tess-4.5-26B-A3B CIRU pack weights (jcbtc @ 833dd7e9) on the SAME E172 IC runtime and flags (model delta only).
TESS_CIRU=/opt/models/staging/tess-4.5-ciru
E172_MEMDIR=${E172_MEMDIR:-$REPO/results/e172/memory}
# E186 (results/e186-prereg.md): CIRU v1.6.0 prefix (ciru-e186), fitted weights as packaged; TF = Tess, IF = Inkling v1.6.0 fit.
# Prebuilt hip_inkling .so and patched ROCr excluded as in E172 (JIT from shipped .hip; stock ROCm 10 SDK ROCr).
CIRU16_SERVE=/home/bench/ciru-e186/prefix/serve.sh
INK16_CIRU=/opt/models/staging/inkling-2-mini-ciru-v16
# E187 (results/e187-prereg.md): UV = Inkling-2-Mini Unbound v3 bundle (jcbtc @ 2fcacfb6) on its CIRU Halo v1.7.0 overlay
# (ciru-e187, same venv/vLLM/transformers pins as E186, same two prebuilt binaries excluded); flags identical to IF.
CIRU17_SERVE=/home/bench/ciru-e187/prefix/serve.sh
INKUV_CIRU=/opt/models/staging/inkling-unbound-v3-halo
# E191 (results/e191-prereg.md): I17 = IF's exact flags and weights on the CIRU v1.7.1 prefix (INT8 KV is its default)
CIRU171_SERVE=/home/bench/ciru-e191/prefix/serve.sh
# E193 (results/e193-prereg.md): DFlash 2 draft weights, incoai/Inkling-2-Mini-DFlash2 @ 4f9088ea (manifests/MANIFEST.md)
DFLASH2=/opt/models/staging/inkling-2-mini-dflash2
E186_TOOLUSE=${E186_TOOLUSE:-0}   # 1 = speed skipped-if-done + tool-use suite (E33) instead of the coding bank
E172_MEMORY=${E172_MEMORY:-0}   # 1 = speed + E170b memory bank instead of the coding bank
FN_GGUF=$M/qwen3.8-flash-next-udq4kxl/Qwen3.8-Flash-Next-UD-Q4_K_XL-00001-of-00004.gguf
FN_MTP=$M/qwen3.8-flash-next-mtp-766911a/mtp-Qwen3.8-Flash-Next-Q8_0.gguf
LLAMA_E166=$REPO/llama.cpp/wt/5297534/build/bin/llama-server   # E166/E167, upstream 2026-11-18
LLAMA_E176=$REPO/var/engines/llama-ae6a7ad2c/build/bin/llama-server   # E176, upstream 2026-11-24
# E196 (2026-12-02): local halves of E195's cloud-vs-local pairs, upstream llama.cpp 616c931e4 (2026-11-30), Q8_0 GGUFs.
LLAMA_E196=$REPO/var/engines/llama-616c931e4/build/bin/llama-server
LLAMA_E198=$REPO/var/engines/llama-59b716523/build/bin/llama-server   # E198
# Own-build test (owner 5 Dec): QOP = Qw4-Q4-OUR-plain, QO8 = Qw4-Q8-OUR, on the llama.cpp build (db7654f) that made the files.
LLAMA_E201=$REPO/llama.cpp/wt/db7654f/build/bin/llama-server
QOP_F=/opt/models/staging/qwen4-own/Qwen4-35B-A3B-Q4_K_M-gg2.gguf
QO8_F=/opt/models/staging/qwen4-own/Qwen4-35B-A3B-Q8_0-gg2.gguf
Q4_Q8=/opt/models/staging/qwen4-35b-a3b-gguf/Qwen4-35B-A3B-Q8_0.gguf
Q4_Q4=/opt/models/staging/qwen4-35b-a3b-gguf/Qwen4-35B-A3B-Q4_K_M.gguf
Q4_BRISK=/opt/models/staging/qwen4-brisk-lora/qwen4-brisk-f16.gguf   # E211, xero0000/qwen4-brisk @ a7bfcc3b (manifests/MANIFEST.md)
# E209: ggml-org re-issued Q4_K_M (@ d41263c4, 3 splits; -m takes shard 1), the file that replaced Q4_Q4 upstream
Q4_Q4N=/opt/models/staging/qwen4-35b-a3b-gguf-reissue/Qwen4-35B-A3B-Q4_K_M-00001-of-00003.gguf
G4_GGUF=/opt/models/staging/gemma-4-26b-a4b-gguf/gemma-4-26B-A4B-it-Q8_0.gguf
NN_GGUF=/opt/models/staging/nemotron-3-nano-30b-gguf/NVIDIA-Nemotron-3-Nano-30B-A3B-Q8_0.gguf
LING_GGUF=$M/ling-3.2-air/Ling-3.2-air-Q3_K_M-00001-of-00002.gguf
HTR_IMG=${E154_HTR_IMG:-ghcr.io/hawgauto/vllm-htr@sha256:cbd537589cc7f2e6e9d73940d5da49a9d956ffbfd795277f54b15787284eeab5}  # E179 overrides with v0.2.5
HTR_MODEL=$M/qwen3.8-flash-next-htr/Htr5Core
HTR_WS=$REPO/var/e177/htr-workspace-131k
STRATA18=$ENG/strata-0.2.18   # E171 arm HY: control 0.1.64 serve/server.py + strata-hy4 0.1.64 hip-halo
HY_CFG=$REPO/results/e171/strata-hy4-sq96.json
GUARD_PID=""
NM_GGUF=$M/nemotron-3.5-super-120b-udq4kxl/NVIDIA-Nemotron-3.5-Super-VL-120B-A12B-UD-Q4_K_XL-00001-of-00003.gguf
SMOKE=${E163_SMOKE:-0}
KW_SUITES=${E154_KW_SUITES:-"l5 pr1 writing kw mt-l4 mt-long tooluse h6-date"}
TU_PREFIX=${E154_TU_PREFIX:-e160}
SKIP_SPEED=${E163_SKIP_SPEED:-0}
TAG=${E154_TAG:-e154}
TRANSCRIPTS=${E163_TRANSCRIPTS:-0}   # 1 = diagnostic re-run of LM's five lost tool tasks with full transcripts (unscored)
E163_TX_TASKS=n1-email,n2-reminder,c4-date-before,c4b-date-before-onlyif,c5b-date-after-onlyif
ledger_for() { case "$1" in S) echo "$LEDGER_DIR/sonnet-ledger.jsonl" ;; O) echo "$LEDGER_DIR/opus-ledger.jsonl" ;; GS) echo "$LEDGER_DIR/gpt61sol-ledger.jsonl" ;; esac; }
GS_BODY='{"usage":{"include":true},"max_tokens":16000,"provider":{"order":["OpenAI"],"allow_fallbacks":false}}'
GS_CEILING=${E154_GS_CEILING:-5}
SONNET_BODY='{"usage":{"include":true},"reasoning":{"max_tokens":8000},"max_tokens":16000,"provider":{"order":["Anthropic"],"allow_fallbacks":false}}'

DRY=0
ARMS=()
for a in "$@"; do
  case "$a" in
    --dry-run) DRY=1 ;;
    S|O|GS|G4L|NNL|IML|Q48|Q44|Q4B|Q4N|Q48L|QLM|QLX|QAB|QOP|QO8|HQ4|NM|LG|LGN|HT|HY|IQ|IM|IL|IC|TC|IO|TF|IF|UV|UP|I17|I17B|I17D|H|Q|QN|T27|TL|OR35|OR122|TS45|TS4|RA|GL|DC|HX|HM|HL|HF|HFL|KFL|K22|K224|KM|KX|LM|LC|HS|H21) ARMS+=("$a") ;;
    *) echo "unknown arg $a. hint: tools/run_e154_arms.sh [--dry-run] S H Q T27 TL"; exit 2 ;;
  esac
done
[ ${#ARMS[@]} -eq 0 ] && { echo "name at least one arm. hint: tools/run_e154_arms.sh S"; exit 2; }

mkdir -p "$RAW" "$TASKDIR"
cd "$REPO" || exit 1
stamp() { printf '[%s] %s\n' "$(date -Is)" "$*" | tee -a "$LOG"; }

# One task file per bank line, in bank order.
mapfile -t TASK_IDS < <(python3 -c "
import json
for line in open('$BANK'):
    t = json.loads(line)
    json.dump(t, open('$TASKDIR/' + t['id'] + '.json', 'w'))
    print(t['id'])
")
N_BANK=$(grep -c . "$BANK")
[ ${#TASK_IDS[@]} -eq "$N_BANK" ] && [ "$N_BANK" -gt 0 ] || { stamp "FATAL: split ${#TASK_IDS[@]} tasks from $N_BANK bank lines in $BANK"; exit 1; }

sampling() {  # vendor sampling per arm (Talus MODELS.md table; Qwen3-Coder card; Anthropic needs 1.0 with thinking)
  case "$1" in
    S|O|GS) echo '{"temperature":1.0}' ;;
    H|HF) echo '{"temperature":1.0,"top_p":0.95,"top_k":20,"min_p":0}' ;;   # HF: no effort sent, template default
    HX) echo '{"temperature":1.0,"top_p":0.95,"top_k":20,"min_p":0,"reasoning_effort":"xhigh"}' ;;
    HM) echo '{"temperature":1.0,"top_p":0.95,"top_k":20,"min_p":0,"reasoning_effort":"medium"}' ;;
    HL|HFL|KFL|K22|K224) echo '{"temperature":1.0,"top_p":0.95,"top_k":20,"min_p":0,"reasoning_effort":"low"}' ;;   # KFL = production config (E198 speed reference)
    Q) echo '{"temperature":0.7,"top_p":0.8,"top_k":20}' ;;
    QN) echo '{"temperature":1.0,"top_p":0.95,"top_k":40}' ;;   # Qwen3-Coder-Next card
    T27) echo '{"temperature":0.8,"top_p":0.95,"top_k":40,"min_p":0.05}' ;;
    TL) echo '{"temperature":1.0,"top_p":1.0,"top_k":20,"min_p":0}' ;;
    OR35|OR122) echo '{"temperature":0.6,"top_p":0.95,"top_k":20}' ;;   # Ornith cards: precise coding
    TS45|TS4) echo '{"temperature":1.0,"top_p":0.95,"top_k":20}' ;;     # Tess-4.5 card (Tess-4 card states none)
    RA) echo '{"temperature":1.0,"top_p":0.95,"top_k":20,"min_p":0,"presence_penalty":0}' ;;   # Raon card, coding
    GL) echo '{"temperature":0.95,"top_p":1.0}' ;;   # GLM-5.3-Flash card, its agentic-coding (DeepSWE) setting
    DC) echo '{"temperature":1.0,"top_p":1.0}' ;;    # deepseek-ai V4.1-Flash-1017 card (the ISTA card states none)
    NM) echo '{"temperature":1.0,"top_p":0.95}' ;;
    HY) echo '{"temperature":0.9,"top_p":1.0}' ;;
    LG|HT) echo '{"temperature":1.0,"top_p":0.95,"top_k":20}' ;;
    G4L) echo '{"temperature":1.0,"top_p":0.95,"top_k":64}' ;;   # E196: google/gemma-4-26B-A4B-it generation_config.json
    Q48|Q44|Q4B|Q4N|QLM|QLX|QAB|QOP|QO8|HQ4) echo '{"temperature":1.0,"top_p":0.95,"top_k":20}' ;;   # reasoning effort: model default (high)
    Q48L) echo '{"temperature":1.0,"top_p":0.95,"top_k":20,"reasoning_effort":"low"}' ;;   # E198 amendment 2: owner "hi v lo thinking"; llama-server maps it to the template kwarg   # E198: Qwen/Qwen4-35B-A3B card, thinking mode
    NNL) echo '{"temperature":1.0,"top_p":1.0}' ;;               # E196: NVIDIA-Nemotron-3-Nano-30B-A3B generation_config.json
    IML) echo '{}' ;;                                              # E196: suites only (runners use temperature 0)
    LGN) echo '{"temperature":1.0,"top_p":0.95,"top_k":20,"chat_template_kwargs":{"enable_thinking":false}}' ;;   # E176 A2: thinking off per request   # Ling-3.2-air card; HTR card (launch_recommended.py)
    IQ|IM|IL) echo '{"temperature":1.0}' ;;   # Inkling generation_config.json: do_sample, temperature 1.0   # Hy4-Flash card: 0.9 / 1.0 / top_k off   # Nemotron-3.5-Super card, text; thinking = template default
  esac
}

arm_args() {  # per-arm harness flags. TL: Talus's Laguna path refuses a request with no max_tokens (its default
  # max_new = context - prompt then fails its own "exceeds the context" check, 2026-11-04 smoke); 32768 never binds a turn.
  # E154_MAX_TOKENS (6 Dec, Rule 17): an explicit per-turn answer budget for every other arm. Without it the harness sends
  # none and Halogen 0.18.23 applies its CHAT_MAX_TOKENS default of 8,192, which cut every production failure on E167.
  case "$1" in
    TL) printf '%s\n' --extra-body '{"max_tokens":32768}' ;;
    *) [ -n "${E154_MAX_TOKENS:-}" ] && printf '%s\n' --extra-body "{\"max_tokens\":$E154_MAX_TOKENS}" ;;
  esac
  return 0
}

SERVER_PID=""
WINDOW_OPEN=0
stop_engines() {
  # llama-server IGNORES SIGTERM once idle (2026-11-04: the Q smoke's server outlived its window by 30 min, so the
  # next idle-down refused and pgrep mistook it for the relay). Escalate to SIGKILL and prove our engines are gone.
  [ -n "$SERVER_PID" ] && kill "$SERVER_PID" 2>/dev/null
  SERVER_PID=""
  [ -n "$GUARD_PID" ] && kill "$GUARD_PID" 2>/dev/null
  GUARD_PID=""
  podman ps -q --filter name=e154- | xargs -r podman stop -t 20 >/dev/null 2>&1
  pkill -u "$(id -u)" -x 'llama-server|talus-server|talus-cli|loom-serve|strata-hy4' 2>/dev/null
  pkill -u "$(id -u)" -f '/home/bench/ciru-e172/venv/bin/python' 2>/dev/null  # IC: vLLM API + EngineCore children
  local i
  for i in $(seq 1 15); do pgrep -u "$(id -u)" -x 'llama-server|talus-server|talus-cli|loom-serve|strata-hy4' >/dev/null || break; sleep 2; done
  if pgrep -u "$(id -u)" -x 'llama-server|talus-server|talus-cli|loom-serve|strata-hy4' >/dev/null; then
    stamp "engine ignored SIGTERM for 30 s; SIGKILL $(pgrep -u "$(id -u)" -x 'llama-server|talus-server|talus-cli|loom-serve|strata-hy4' | xargs)"
    pkill -9 -u "$(id -u)" -x 'llama-server|talus-server|talus-cli|loom-serve|strata-hy4' 2>/dev/null
    sleep 3
  fi
  if pgrep -u "$(id -u)" -x 'llama-server|talus-server|talus-cli|loom-serve|strata-hy4' >/dev/null; then stamp "FATAL: our engine survived SIGKILL"; return 1; fi
  return 0
}
# F198: an engine's PROCESS exit is not its GPU memory release - amdgpu frees the VM asynchronously (kfd_process_wq_release).
# 2026-11-23 01:18Z: IM's llama-server started 1 s after IL's Loom engine (29 GiB GTT) exited, got -ENOMEM updating
# BO_VA, died, and amdgpu_vm_pt_free oopsed on its teardown - kernel panic, kdump, reboot. Before every local engine
# start, wait for GTT to fall back to the level measured when the window opened, then settle; refuse the arm otherwise.
GTT_BASELINE_MIB=""
gtt_mib() { echo $(( $(cat /sys/class/drm/card0/device/mem_info_gtt_used) >> 20 )); }
gpu_settle() {  # gpu_settle <arm>; 0 = GTT back within 2 GiB of baseline (then 10 s settle), 1 = not within 180 s
  local i g
  [ -n "$GTT_BASELINE_MIB" ] || { stamp "FATAL: gpu_settle before a GTT baseline was taken"; return 1; }
  for i in $(seq 1 90); do
    g=$(gtt_mib)
    if [ "$g" -le $((GTT_BASELINE_MIB + 2048)) ]; then
      sleep 10
      stamp "$1 GPU settle: GTT ${g} MiB (baseline ${GTT_BASELINE_MIB}) after $(( (i - 1) * 2 ))s + 10s settle"
      return 0
    fi
    sleep 2
  done
  stamp "FAIL $1: GTT still $(gtt_mib) MiB after 180 s (baseline ${GTT_BASELINE_MIB}) - previous engine's GPU memory not released, arm not started"
  return 1
}
# A serving unit (gateway, or Halogen solo) AND a clear flag: a set flag answers 503 whatever is running.
relay_serving() {
  local s
  s=$(sudo -n "$WINDOW" status 2>/dev/null)
  grep -q 'ACTIVE (serving' <<<"$s" && grep -q 'maintenance flag: clear' <<<"$s"
}
# "active" is not "answering": Halogen takes 1-2 min to load after `up` (2026-11-18: an immediate check warned NOT
# serving over a box that passed the probe minutes later). Poll the unit, then prove it end to end with the
# production probe's code check (--dry-run writes nothing).
verify_restored() {  # the probe is the authority; the status line is reported beside it, never instead of it
  local t st
  for t in $(seq 1 24); do
    if timeout 120 python3 "$REPO/tools/production_probe.py" --dry-run --only code >>"$LOG" 2>&1; then
      relay_serving && st="window status agrees" || st="window status DISAGREES (installed relay_bench_window.sh older than a7918e8?)"
      stamp "relay restored, VERIFIED: production probe (code) passed; $st"; return 0
    fi
    sleep 15
  done
  stamp "WARNING: production probe still failing 6+ min after 'up' - run: sudo $WINDOW up, then $WINDOW status; log $LOG"; return 1
}
# GPU lock shared with sparkscene (owner 2026-11-30; scene tools/gpu_lock.py): taken when the window opens, dropped in
# cleanup. Interrupt-and-resume (owner 2026-11-30): pause with `tools/bench_pause.sh <raw dir>` (TERM -> cleanup restores
# the relay); rerun the same command to resume - finished items are skipped (coding per task, memory per task, tool use
# per task via --resume, speed if speed.json exists). The PID file is how bench_pause.sh finds this runner.
GPU="python3 /home/bench/sparkbench/tools/gpu.py"  # docs/GPU-SHARING.md; same lock file as scene gpu_lock.py
LOCK_HELD=0
echo $$ > "$RAW/runner.pid"
cleanup() {
  [ "$LOCK_HELD" -eq 1 ] && $GPU release bench >>"$LOG" 2>&1
  rm -f "$RAW/runner.pid"
  # Only a run that opened the window owns engines. A cloud-only run (S/O) must not pkill a concurrent local run's
  # engine when it exits (E156 runs cloud and local arms side by side).
  [ "$WINDOW_OPEN" -eq 1 ] && stop_engines
  if [ "$WINDOW_OPEN" -eq 1 ]; then
    sudo "$WINDOW" up 2>&1 | tee -a "$LOG"
    verify_restored
  fi
}
trap cleanup EXIT

start() {
  local arm=$1 slog=$2
  local podman_gpu=(--device /dev/kfd --device /dev/dri --group-add keep-groups --ipc=host --ulimit memlock=-1:-1)
  case "$arm" in
    H|HX|HM|HL|HF|HFL|KFL|K22|K224|KM|KX|HS|H21)
      local tmpl=() img=$HALO_IMAGE henv=()
      case "$arm" in HF|HFL|KFL|K22|K224) tmpl=(-v "$FROGGERIC:/models/tokenizer/chat_template.jinja:ro") ;; esac
      [ "$arm" = H21 ] && img=$HALO_IMAGE21
      # K22 (upgrade gate, 7 Dec): production's settings on Halogen 0.22.3 - same flags, template and the one env line
      [ "$arm" = K22 ] && { img=$HALO_IMAGE223; henv=(--pull=never -e HALOGEN_MAX_TOKENS_DEFAULT=65536); }
      # K224 (owner 8 Dec "get the new version 0.22.4 and test"): K22 with the 0.22.4 image, nothing else changed
      [ "$arm" = K224 ] && { img=$HALO_IMAGE224; henv=(--pull=never -e HALOGEN_MAX_TOKENS_DEFAULT=65536); }
      podman run -d --rm --name "e154-$arm" "${podman_gpu[@]}" "${henv[@]}" -p "127.0.0.1:$PORT:8731" \
        -v "$HALO:/models:ro" "${tmpl[@]}" "$img" >>"$slog" 2>&1
      (podman logs -f "e154-$arm" >>"$slog" 2>&1 &) ;;
    LM)  # flags from the package README; cwd = package dir so relative card paths resolve
      (cd "$(dirname "$LOOM_PKG")" && exec "$LOOM_SERVE" --model="$LOOM_PKG" '--device=amdgpu://?completion_spin_ns=4294967295' \
        --pool_backing=fixed --listen=127.0.0.1:$PORT) >"$slog" 2>&1 &
      SERVER_PID=$! ;;
    LC)  # AMD's 1-stream baseline flags (-cram 0, MTP draft, -np 1, -c 65536) on our build; -fa on as every arm here
      "$LLAMA_E163" -m "$FN_GGUF" -md "$FN_MTP" --spec-type draft-mtp -ngl 999 -ngld 999 -cram 0 -c 65536 -np 1 -fa on \
        --jinja --host 127.0.0.1 --port "$PORT" --no-webui >"$slog" 2>&1 &
      SERVER_PID=$! ;;
    Q)
      "$LLAMA" -m "$CODER" -c 131072 -fa on -ngl 999 --jinja --host 127.0.0.1 --port "$PORT" --no-webui >"$slog" 2>&1 &
      SERVER_PID=$! ;;
    QN)
      "$LLAMA" -m "$CODER_NEXT" -c 131072 -fa on -ngl 999 --jinja --host 127.0.0.1 --port "$PORT" --no-webui >"$slog" 2>&1 &
      SERVER_PID=$! ;;
    T27) "$TALUS/bin/talus-server" --config "$T27_CFG" --host 127.0.0.1 --port "$PORT" >"$slog" 2>&1 & SERVER_PID=$! ;;
    TL) "$TALUS/bin/talus-server" --config "$TL_CFG" --host 127.0.0.1 --port "$PORT" >"$slog" 2>&1 & SERVER_PID=$! ;;
    OR35|OR122|TS45|TS4|RA)
      local bin=$LLAMA_NEW gguf extra=()
      case "$arm" in
        OR35) gguf=$M/ornith-1.5-35b-a3b/Ornith-1.5-35B-Q8_0.gguf ;;
        OR122) gguf=$M/ornith-1.5-122b/Ornith-1.5-122B-Q5_K_M.gguf ;;
        TS45) gguf=$M/tess-4.5-27b/Tess-4.5-27B-Q8_0.gguf
              extra=(-md "$M/tess-4.5-27b/mtp-Tess-4.5-27B-Q8_0.gguf" --spec-type draft-mtp -ngld 999) ;;
        TS4) gguf=$M/tess-4-35b-a3b/Tess-4-35B-A3B-Q8_0-MTP-Q4D-Q4H-PV64K.gguf ;;
        RA) bin=$LLAMA_RAON; gguf=$M/raon-1-mini-preview/raon-1-mini-preview-Q8_0.gguf ;;
      esac
      "$bin" -m "$gguf" "${extra[@]}" -c 131072 -fa on -ngl 999 --jinja --host 127.0.0.1 --port "$PORT" --no-webui >"$slog" 2>&1 &
      SERVER_PID=$! ;;
    GL|DC)
      local gguf extra=()
      case "$arm" in
        GL) gguf=$M/glm-5.3-flash/GLM-5.3-Flash-UD-IQ2_XXS-00001-of-00004.gguf ;;
        # -m takes shard 1; llama.cpp opens 2-6 from the same dir (6 = the Engram symlink, mmapped from disk).
        DC) gguf=$M/dsv41-flash-coder/DeepSeek-V4.1-Flash-1017-GSQ-RCO-Coder-IQ2_XXS-00001-of-00006.gguf
            extra=(--reasoning on --reasoning-effort 50) ;;
      esac
      "$LLAMA_E155" -m "$gguf" "${extra[@]}" -c "${E155_CTX:-131072}" -fa on -ngl 999 --jinja --host 127.0.0.1 --port "$PORT" --no-webui >"$slog" 2>&1 &
      SERVER_PID=$! ;;
    HY)  # E171: Strata serve wraps strata-hy4 (line protocol); O_DIRECT keeps Engram reads out of the page cache (F193)
      (cd "$STRATA18/control" && exec env HY4_ENGRAM_ODIRECT=1 "$STRATA18/control/python/bin/python3.12" serve/server.py \
        --engine strata --config "$HY_CFG" --port "$PORT") >"$slog" 2>&1 &
      SERVER_PID=$!
      "$REPO/qwen-image/mem_guard.sh" proc:strata-hy4 12 >>"$RAW/mem_guard.log" 2>&1 &
      GUARD_PID=$! ;;
    IQ|IM)  # E172: same build and flags for both files; -np 1 as E170
      local gguf=$INK_Q8; [ "$arm" = IM ] && gguf=$INK_UQ4
      "$LLAMA_E172" -m "$gguf" -c 65536 -np 1 -fa on -ngl 999 --jinja --host 127.0.0.1 --port "$PORT" --no-webui >"$slog" 2>&1 &
      SERVER_PID=$! ;;
    QLX)  # E210: Loom 0.3.0 on the unsloth UD-Q4_K_XL package with MTP drafting ON; flags exactly as the package/post gives them
      (cd "$(dirname "$Q4X_LOOM_PKG")" && exec "$LOOM3_SERVE" --model="$Q4X_LOOM_PKG" --preset=vision-mtp '--device=amdgpu://?completion_spin_ns=4294967295' \
        --listen=127.0.0.1:$PORT) >"$slog" 2>&1 &
      SERVER_PID=$! ;;
    QLM)  # E199: Loom 0.3.0, the package README's Strix Halo flags; cwd = package dir (as IL)
      (cd "$(dirname "$Q4_LOOM_PKG")" && exec "$LOOM3_SERVE" --model="$Q4_LOOM_PKG" --preset=chat '--device=amdgpu://?completion_spin_ns=4294967295' \
        --pool_backing=fixed --listen=127.0.0.1:$PORT) >"$slog" 2>&1 &
      SERVER_PID=$! ;;
    IL)  # E172: package README flags minus --parameter_mode=preload (A1: 0.3.0 rejects it); cwd = package dir so relative card paths resolve
      (cd "$(dirname "$INK_LOOM_PKG")" && exec "$LOOM3_SERVE" --model="$INK_LOOM_PKG" '--device=amdgpu://?completion_spin_ns=4294967295' \
        --pool_backing=fixed --listen=127.0.0.1:$PORT) >"$slog" 2>&1 &
      SERVER_PID=$! ;;
    IC|TC|IO)  # E172 A3: CIRU single mode (one stream, DSpark K=7, as the card's B=1 default), 64K context like IQ/IM
      # E185 A1: TC = Tess, IO = Inkling, both --original-weights (the Tess pack has no v1.4.0 fitted expert banks)
      cm=$INK_CIRU; ow=(); [ "$arm" = TC ] && cm=$TESS_CIRU; case "$arm" in TC|IO) ow=(--original-weights) ;; esac
      "$CIRU_SERVE" --model "$cm" "${ow[@]}" --mode single --context 65536 --seqs 1 --tools --host 127.0.0.1 --port "$PORT" >"$slog" 2>&1 &
      SERVER_PID=$! ;;
    TF|IF)  # E186: v1.6.0 single mode, DSpark K=7, fitted weights auto-detected from the model dir, 128K context
      cm=$INK16_CIRU; [ "$arm" = TF ] && cm=$TESS_CIRU
      "$CIRU16_SERVE" --model "$cm" --mode single --context 131072 --seqs 1 --tools --host 127.0.0.1 --port "$PORT" >"$slog" 2>&1 &
      SERVER_PID=$! ;;
    UV)  # E187: IF's exact flags on the v1.7.0 prefix; fitted Coda C1 v3 banks auto-detected from the bundle dir
      "$CIRU17_SERVE" --model "$INKUV_CIRU" --mode single --context 131072 --seqs 1 --tools --host 127.0.0.1 --port "$PORT" >"$slog" 2>&1 &
      SERVER_PID=$! ;;
    I17)  # E191: IF (E186) flags and fitted v1.6.0 weights, v1.7.1 code
      "$CIRU171_SERVE" --model "$INK16_CIRU" --mode single --context 131072 --seqs 1 --tools --host 127.0.0.1 --port "$PORT" >"$slog" 2>&1 &
      SERVER_PID=$! ;;
    I17B)  # E192: I17 with 16-bit KV (--kv-bf16): v1.7.1 code without its INT8 default
      "$CIRU171_SERVE" --model "$INK16_CIRU" --mode single --context 131072 --seqs 1 --tools --kv-bf16 --host 127.0.0.1 --port "$PORT" >"$slog" 2>&1 &
      SERVER_PID=$! ;;
    I17D)  # E193: I17 (INT8 KV default) with the DFlash 2 drafter instead of the bundled DSpark - the maker's tested pairing
      "$CIRU171_SERVE" --model "$INK16_CIRU" --mode single --context 131072 --seqs 1 --tools --dflash2 "$DFLASH2" --host 127.0.0.1 --port "$PORT" >"$slog" 2>&1 &
      SERVER_PID=$! ;;
    UP)  # E189: UV exactly, plus --prefix-cache (E188 ran with prefix caching OFF, the --mode single default)
      "$CIRU17_SERVE" --model "$INKUV_CIRU" --mode single --context 131072 --seqs 1 --tools --prefix-cache --host 127.0.0.1 --port "$PORT" >"$slog" 2>&1 &
      SERVER_PID=$! ;;
    G4L|NNL|IML)  # E196: Q8_0 on upstream 616c931e4; -c 163840 fits mt-long (137,602 needed); -np omitted (E89)
      local gguf=$G4_GGUF; [ "$arm" = NNL ] && gguf=$NN_GGUF; [ "$arm" = IML ] && gguf=$INK_Q8
      "$LLAMA_E196" -m "$gguf" -c 163840 -fa on -ngl 999 --jinja --host 127.0.0.1 --port "$PORT" --no-webui >"$slog" 2>&1 &
      SERVER_PID=$! ;;
    HQ4)  # E203: Qwen4-35B-A3B ht4 on Halogen 0.22.0 (digest-pinned), the doc's podman flags, the model's own tokenizer,
      # default context 262,144 and 4 slots; answer cap raised to 150,000 (0.22.0 default 65,536 refused a long request)
      podman run -d --rm --pull=never --name "e154-$arm" "${podman_gpu[@]}" -p "127.0.0.1:$PORT:8731" \
        -e HALOGEN_CHECKPOINT="/models/$(basename "$HALO_Q4")" -e HALOGEN_MAX_TOKENS_CAP=150000 \
        -v "$(dirname "$HALO_Q4"):/models:ro" -v "$(dirname "$HALO_Q4")/tokenizer:/tokenizer:ro" "$HALO_IMAGE22" >>"$slog" 2>&1
      (podman logs -f "e154-$arm" >>"$slog" 2>&1 &) ;;
    QOP|QO8)  # own builds, default thinking like Q44; -c explicit
      local of=$QOP_F; [ "$arm" = QO8 ] && of=$QO8_F
      "$LLAMA_E201" -m "$of" -c 163840 -fa on -ngl 999 --jinja --host 127.0.0.1 --port "$PORT" --no-webui >"$slog" 2>&1 &
      SERVER_PID=$! ;;
    Q48|Q44|Q4B|Q4N|Q48L|QAB)  # E198 (Q4N = E209, same build and flags as Q44): Qwen4-35B-A3B on upstream 59b716523 (first build with "model: qwen4" #33626); -c explicit (native 1M)
      local q4=$Q4_Q8; [ "$arm" = Q44 ] && q4=$Q4_Q4; [ "$arm" = Q4N ] && q4=$Q4_Q4N; [ "$arm" = QAB ] && q4=$Q4_ABL   # Q48L = Q8_0 at low effort
      local lora=(); [ "$arm" = Q4B ] && { q4=$Q4_Q4; lora=(--lora "$Q4_BRISK"); }   # E211: Q44 plus the Brisk adapter at scale 1
      "$LLAMA_E198" -m "$q4" "${lora[@]}" -c 163840 -fa on -ngl 999 --jinja --host 127.0.0.1 --port "$PORT" --no-webui >"$slog" 2>&1 &
      SERVER_PID=$! ;;
    LG|LGN)  # E176: -m takes shard 1 of 2; -np omitted (auto slots keep the unified KV pool, E89)
      "$LLAMA_E176" -m "$LING_GGUF" -c 131072 -fa on -ngl 999 --jinja --host 127.0.0.1 --port "$PORT" --no-webui >"$slog" 2>&1 &
      SERVER_PID=$! ;;
    HT)  # E177: evict model + container-storage page cache, then keep evicting every 20 s until the port answers
      mkdir -p "$HTR_WS"
      python3 "$REPO/tools/evict_page_cache.py" "$HTR_MODEL" "$HOME/.local/share/containers/storage" >>"$LOG" 2>&1
      podman run -d --rm --init --pull=never --name "e154-$arm" \
        --device /dev/kfd --device /dev/dri --group-add keep-groups --userns=keep-id:uid=1000,gid=1000 \
        --pids-limit 8192 --shm-size 16g --ulimit core=0 --security-opt no-new-privileges:true \
        -e VLLM_NO_USAGE_STATS=1 -e DO_NOT_TRACK=1 -p "127.0.0.1:$PORT:8000" \
        --mount "type=bind,src=$HTR_MODEL,dst=/model,readonly" --mount "type=bind,src=$HTR_WS,dst=/workspace" \
        "$HTR_IMG" /model --host 0.0.0.0 --port 8000 --max-model-len 131072 --max-num-seqs 1 \
        --max-num-batched-tokens 2048 --kv-cache-memory-bytes 8589934592 >>"$slog" 2>&1
      (podman logs -f "e154-$arm" >>"$slog" 2>&1 &)
      ( for _ in $(seq 1 120); do
          timeout 4 python3 -c "import urllib.request; urllib.request.urlopen('http://127.0.0.1:$PORT/v1/models', timeout=3)" 2>/dev/null && break
          python3 "$REPO/tools/evict_page_cache.py" "$HTR_MODEL" "$HOME/.local/share/containers/storage" 2>&1 | tail -1 >>"$LOG"
          sleep 20
        done ) & ;;
    NM)  # E166: -m takes shard 1 of 3; -np omitted (auto slots keep the unified KV pool, E89)
      "$LLAMA_E166" -m "$NM_GGUF" -c 131072 -fa on -ngl 999 --jinja --host 127.0.0.1 --port "$PORT" --no-webui >"$slog" 2>&1 &
      SERVER_PID=$! ;;
  esac
}

wait_ready() {  # wait_ready <arm>; 0 = ready, 1 = not ready in 900 s, 2 = the engine died while loading
  local t id n=180
  case "$1" in IC|TC|IO|TF|IF|UV|UP|I17|I17B|I17D) n=720 ;; esac
  [ "$1" = HT ] && n=360   # HT: first start with a new profile compiles (E177: 458 s at 40K context)   # IC: first vLLM start JIT-builds the HIP prefill kernel and Triton caches (up to 1 h)
  for t in $(seq 1 $n); do
    id=$(python3 -c "import json,urllib.request;print(json.load(urllib.request.urlopen('$URL/v1/models',timeout=5))['data'][0]['id'])" 2>/dev/null) && { echo "$id"; return 0; }
    # A dead engine never becomes ready: E166's NM smoke died 6 s into the load (ErrorDeviceLost) and this loop kept
    # polling for the full 900 s. A process engine has SERVER_PID; a Halogen engine is the e154-<arm> container.
    if [ -n "$SERVER_PID" ] && ! kill -0 "$SERVER_PID" 2>/dev/null; then return 2; fi
    if [ -z "$SERVER_PID" ] && [ -z "$(podman ps -q --filter "name=e154-$1" 2>/dev/null)" ] && [ "$t" -gt 2 ]; then return 2; fi
    sleep 5
  done
  return 1
}

# E160 (prereg results/e160-prereg.md): knowledge-work and writing suites against the engine this runner started.
# Each suite writes one file under $RAW/<arm>/ and is skipped when that file exists, so a relaunch resumes.
kw_effort() { case "$1" in KFL|K22|K224|LM|HS|Q48L) echo low ;; KM) echo medium ;; KX) echo xhigh ;; TF|IF|UV|UP|I17|I17B|I17D|G4L|NNL|IML|Q48|Q44|Q4B|Q4N|QLM|QLX|QAB|QOP|QO8|HQ4) echo default ;; esac; }  # E186: default thinking (prereg)
run_kw_suite() {
  local arm=$1 eff out rc; eff=$(kw_effort "$arm"); mkdir -p "$RAW/$arm"
  local sport=${SUITE_PORT:-$PORT}; local surl=http://127.0.0.1:$sport
  # 65536 since 7 Dec (was 32768): 4 of 7 Flash-Next writing answers and 2 of 12 QAB answers ended at exactly 32,768 (scouting/max-tokens-32k-cut). Results before this date carry the old cap.
  local common=(--port "$sport" --ctx 262144 --max-tokens 65536 --thinking "$eff")
  for suite in $KW_SUITES; do
    out=$RAW/$arm/$suite.json
    if [ -s "$out" ]; then stamp "$arm $suite: already done, skipped"; continue; fi
    stamp "$arm $suite start (reasoning_effort $eff)"
    case "$suite" in
      l5|pr1) timeout 21600 python3 "$REPO/tools/run_ps_eval.py" --model halogen-qwen3.8-flash-next --external \
                --label "$arm-$suite" --tier "$suite" --out "$out" "${common[@]}" >>"$RAW/$arm/$suite.log" 2>&1 ;;
      writing) timeout 21600 python3 "$REPO/tools/run_writing_eval.py" --model halogen-qwen3.8-flash-next --external \
                --label "$arm-writing" --out "$out" "${common[@]}" >>"$RAW/$arm/$suite.log" 2>&1 ;;
      kw) timeout 21600 python3 "$REPO/tools/run_kw_eval.py" --label "$arm-kw" --pack l --item-packs s,m,l \
                --out "$out" "${common[@]}" >>"$RAW/$arm/$suite.log" 2>&1 ;;
      mt-l4|mt-long) timeout 21600 python3 "$REPO/tools/run_multiturn_eval.py" --model halogen-qwen3.8-flash-next \
                --external --conversation "${suite#mt-}" --label "$arm-$suite" --out "$out" "${common[@]}" \
                >>"$RAW/$arm/$suite.log" 2>&1 ;;
      tooluse) timeout 21600 "$REPO/var/tooluse-venv/bin/python3" "$REPO/tools/tooluse_harness_v2.py" --base-url "$surl" --label "$TU_PREFIX-$arm" --model "${model:-x}" \
                --runs 3 --max-rounds 4 --max-tokens 65536 --thinking "$eff" --resume >>"$RAW/$arm/$suite.log" 2>&1 \
                && cp "$REPO/results/tool-use/E33-results-$TU_PREFIX-$arm.json" "$out" ;;
      h6-date) timeout 21600 python3 "$REPO/tools/run_h6_date_arm.py" --model halogen-qwen3.8-flash-next \
                --base-url "$surl" --tools on --tier l4-date --label "$arm-h6" --out "$out" --ctx 262144 \
                --max-tokens 65536 --thinking "$eff" >>"$RAW/$arm/$suite.log" 2>&1 ;;
    esac
    rc=$?
    stamp "$arm $suite: rc=$rc $(tail -1 "$RAW/$arm/$suite.log" | cut -c1-160)"
  done
}

bank_arm() {  # commit + push one arm's raw results (bank both sides)
  local arm=$1
  [ "$NOBANK" = 1 ] && { stamp "arm $arm: banking left to the caller (E154_NOBANK=1)"; return 0; }
  # Strip transcripts/diffs BEFORE committing: full records quote private repos (E168 8754e7f pushed them unstripped).
  # Full copies go to the gitignored sibling transcripts/<arm>; refuse to bank if that directory would be tracked.
  local keep; keep="$(dirname "$RAW")/transcripts/$arm"
  if ! git -C "$REPO" check-ignore -q "$keep/probe.json"; then
    stamp "WARNING: $keep is not gitignored - NOT banking arm $arm; strip and commit by hand"; return 0
  fi
  if ! python3 "$REPO/tools/strip_task_transcripts.py" "$RAW/$arm" "$keep" >>"$LOG" 2>&1; then
    stamp "WARNING: stripping arm $arm failed - NOT banking; strip and commit by hand"; return 0
  fi
  git -C "$REPO" add "$RAW/$arm" "$LOG" 2>/dev/null
  local ledger; ledger=$(ledger_for "$arm")
  [ -n "$ledger" ] && git -C "$REPO" add "$ledger"
  git -C "$REPO" commit -q -m "data($TAG): arm $arm raw results ($(ls "$RAW/$arm"/*.json 2>/dev/null | wc -l) task files)" -- "$RAW/$arm" "$LOG" $ledger \
    && git -C "$REPO" push -q && stamp "banked arm $arm: $(git -C "$REPO" log --oneline -1)" \
    || stamp "WARNING: banking arm $arm failed - commit by hand before the next session"
}

hy_speed() {  # E171: E163 speed block once, with the engine's disk reads around it (P6: Engram is read during decode)
  mkdir -p "$RAW/HY"
  if [ -s "$RAW/HY/speed.json" ]; then stamp "HY speed: already done, skipped"; return 0; fi
  local pid r0 r1; pid=$(pgrep -u "$(id -u)" -x strata-hy4 | head -1)
  r0=$(awk '/^read_bytes/ {print $2}' "/proc/$pid/io" 2>/dev/null)
  stamp "HY speed start (engine pid $pid, read_bytes $r0)"
  timeout 3600 python3 "$REPO/tools/e163_speed.py" --label HY --base "$URL" --thinking-off kwargs \
    --out "$RAW/HY/speed.json" >>"$RAW/HY/speed.log" 2>&1
  stamp "HY speed: rc=$? $(tail -1 "$RAW/HY/speed.log" | cut -c1-220)"
  r1=$(awk '/^read_bytes/ {print $2}' "/proc/$pid/io" 2>/dev/null)
  printf '{"pid": %s, "read_bytes_before": %s, "read_bytes_after": %s}\n' "${pid:-null}" "${r0:-null}" "${r1:-null}" >"$RAW/HY/engine_io.json"
  stamp "HY engine read_bytes over speed block: before $r0 after $r1"
}

run_bank() {  # run_bank <arm> <model id> <endpoint> [extra harness args...]
  local arm=$1 model=$2 endpoint=$3; shift 3
  mkdir -p "$RAW/$arm"
  # Whole-stack rule (owner 7 Dec: "look at EVERY aspect of the entire stack ... the last time"): an arm with no
  # sampling entry, or one naming no temperature, silently ran GREEDY (coding_harness.py sends temperature 0.0 when
  # --sampling is empty) or the server's own default ({}). E186-E189's CIRU coding arms ran greedy against cards that
  # say 1.0. Refuse instead; a pre-registered greedy run sets E154_ALLOW_GREEDY=1 and says why in its prereg.
  local samp; samp=$(sampling "$arm")
  # E208 (temperature sweep): E154_TEMPERATURE replaces ONLY the temperature in the arm's card sampling; top_p, top_k,
  # min_p and the rest stay as the card says, so one setting changes at a time.
  if [ -n "${E154_TEMPERATURE:-}" ]; then
    samp=$(python3 -c 'import json,sys; d=json.loads(sys.argv[1] or "{}"); d["temperature"]=float(sys.argv[2]); print(json.dumps(d))' "$samp" "$E154_TEMPERATURE") || return 1
  fi
  if ! printf '%s' "$samp" | grep -q '"temperature"' && [ "${E154_ALLOW_GREEDY:-0}" != 1 ]; then
    stamp "$arm: REFUSED - no sampling with a temperature for this arm (got '${samp}'). Add the model card's sampling to sampling(), or declare E154_ALLOW_GREEDY=1 in the prereg"
    return 1
  fi
  local id rc k=0
  for id in "${TASK_IDS[@]}"; do
    k=$((k + 1))
    # Resume skips a finished task, but NOT one cut off by a pause or timeout: a "killed" or "harness-error" record is
    # an interruption, not a result, so it is moved aside and the task reruns (owner 2026-11-30, resume as if never
    # interrupted). Also a "no-terminal-record" placeholder, and any record holding a vLLM "abort": the engine was
    # stopped mid-answer and the harness logs that as model-done (E188 task 5, 2026-11-30); no finished task in
    # E100-E188 contains one.
    if [ -s "$RAW/$arm/$id.json" ]; then
      if grep -qE '"stop_reason": *"(killed|harness-error|no-terminal-record)"|"finish_reason": *"abort"' "$RAW/$arm/$id.json"; then
        mv "$RAW/$arm/$id.json" "$RAW/$arm/$id.interrupted-$(date +%H%M%S).json"
        stamp "$arm $k/$N_BANK $id: previous attempt was interrupted, rerunning"
      else stamp "$arm $k/$N_BANK $id: already done, skipped"; continue; fi
    fi
    if [ "$DEADLINE" -gt 0 ] && [ "$(date +%s)" -ge "$DEADLINE" ]; then stamp "$arm $k/$N_BANK $id: NOT RUN - past E154_DEADLINE"; continue; fi
    # The harness enforces TASK_TIMEOUT itself (HARNESS_VERSION 2026-11-15.1). This outer bound is a backstop sized
    # for the fail-before and after verifies (up to 600 s each) plus setup; SIGTERM first so the harness writes a
    # "killed" record, SIGKILL 60 s later leaves its "started" stub. E158's +600 killed OR122 clearmail with no record.
    timeout -k 60 $((TASK_TIMEOUT + 1500)) python3 tools/coding_harness.py "$model" --task "$TASKDIR/$id.json" --endpoint "$endpoint" \
      --timeout "$TASK_TIMEOUT" --isolate "$ISOLATE" --sampling "$samp" --output "$RAW/$arm/$id.json" "$@" >>"$RAW/$arm/harness.log" 2>&1
    rc=$?
    stamp "$arm $k/$N_BANK $id: rc=$rc $(python3 -c "import json;r=json.load(open('$RAW/$arm/$id.json'));print(r['status'],'turns',r['turns'],'wall',round(r['wall_time']),'s cost',round(r['usage']['cost_usd'],4))" 2>&1 | tail -1)"
    if { [ "$arm" = S ] || [ "$arm" = O ] || [ "$arm" = GS ]; } && grep -q BudgetExceeded "$RAW/$arm/harness.log"; then stamp "$arm: budget ceiling reached - arm stops here"; break; fi
  done
}

for a in "${ARMS[@]}"; do stamp "arm requested: $a"; done
[ "$DRY" -eq 1 ] && { stamp "dry run: ${#TASK_IDS[@]} tasks split to $TASKDIR"; exit 0; }

for arm in "${ARMS[@]}"; do
  if [ "$arm" = GS ]; then
    ledger=$(ledger_for GS); mkdir -p "$(dirname "$ledger")"
    ORK="$(python3 /opt/vault/tools/vault_get.py SPARKBENCH_OPENROUTER_API_KEY)" || { stamp "FATAL: vault read failed"; exit 1; }
    export ORK
    stamp "GS start (openai/gpt-6.1-sol, isolate $ISOLATE, ceiling \$$GS_CEILING); ledger spent so far \$$(python3 -c "import sys;sys.path.insert(0,'tools');from coding_harness import CostLedger;print(round(CostLedger('$ledger',$GS_CEILING).spent(),4))")"
    run_bank GS openai/gpt-6.1-sol https://openrouter.ai/api/v1 --api-key env:ORK \
      --usd-ceiling "$GS_CEILING" --ledger "$ledger" --extra-body "$GS_BODY"
    unset ORK
    bank_arm GS
    continue
  fi
  if [ "$arm" = S ] || [ "$arm" = O ]; then
    [ "$arm" = S ] && cmodel=anthropic/claude-sonnet-5.5 || cmodel=anthropic/claude-opus-5.5
    ledger=$(ledger_for "$arm"); mkdir -p "$(dirname "$ledger")"
    ORK="$(python3 /opt/vault/tools/vault_get.py SPARKBENCH_OPENROUTER_API_KEY)" || { stamp "FATAL: vault read failed"; exit 1; }
    export ORK
    stamp "$arm start ($cmodel, isolate $ISOLATE); ledger spent so far \$$(python3 -c "import sys;sys.path.insert(0,'tools');from coding_harness import CostLedger;print(round(CostLedger('$ledger',25).spent(),4))")"
    run_bank "$arm" "$cmodel" https://openrouter.ai/api/v1 --api-key env:ORK \
      --usd-ceiling 25 --ledger "$ledger" --prompt-cache --extra-body "$SONNET_BODY"
    unset ORK
    bank_arm "$arm"
    continue
  fi
  if [ "$WINDOW_OPEN" -eq 0 ]; then
    stop_engines || exit 1   # clear our own leftovers first
    # Resumable (rule 5), longest gap to a safe stop ~60 min (one coding task), loads big models (fault latch applies);
    # --pid $$ ties the lease to this runner, so a crashed runner frees the GPU.
    $GPU request bench "run_e154_arms ${ARMS[*]} ($RAW)" --resumable --breakpoint-min 60 --big-load --pid $$ >>"$LOG" 2>&1 \
      || { stamp "GPU not granted: $($GPU status | tr '\n' ' ') - not opening the window"; exit 3; }
    LOCK_HELD=1
    stamp "=== opening idle window ==="
    WINDOW_OPEN=1   # set BEFORE the call: a half-done idle-down must still be restored
    sudo "$WINDOW" idle-down 2>&1 | tee -a "$LOG"
    if pgrep -x llama-server >/dev/null; then stamp "FATAL: llama-server still running after idle-down"; exit 1; fi
    # The baseline has the same race: idle-down stops Halogen, whose GTT also frees asynchronously. Take it only once
    # three consecutive 5 s readings agree within 256 MiB (cap 180 s), or a still-falling level reads as idle.
    prev=$(gtt_mib); same=0
    for _ in $(seq 1 36); do
      sleep 5; g=$(gtt_mib)
      if [ $(( g > prev ? g - prev : prev - g )) -le 256 ]; then same=$((same + 1)); else same=0; fi
      prev=$g; [ "$same" -ge 2 ] && break
    done
    [ "$same" -ge 2 ] || { stamp "FATAL: GTT never stabilised after idle-down (last ${prev} MiB)"; exit 1; }
    GTT_BASELINE_MIB=$prev
    stamp "window open, VERIFIED: no llama-server; kernel $(uname -r); GPU busy $(cat /sys/class/drm/card0/device/gpu_busy_percent)%; GTT baseline ${GTT_BASELINE_MIB} MiB"
  fi
  gpu_settle "$arm" || continue
  case "$arm" in  # E199: download gate (incl. gguf-radar) must have passed or cleared every weight file before first load
    QAB) gfiles=("$Q4_ABL") ;;
    HQ4) gfiles=("$(dirname "$HALO_Q4")"/*.hgn) ;;
    QLM) gfiles=("$(dirname "$Q4_LOOM_PKG")"/parameter/*.gguf) ;;
    QLX) gfiles=("$(dirname "$Q4X_LOOM_PKG")"/parameter/*.gguf) ;;
    *) gfiles=() ;;
  esac
  if [ "${#gfiles[@]}" -gt 0 ] && ! python3 "$REPO/tools/download_gate.py" check "${gfiles[@]}" >>"$RAW/gate-check.log" 2>&1; then
    stamp "FAIL $arm: download gate check failed for ${gfiles[*]} - see $RAW/gate-check.log"; continue
  fi
  slog=$RAW/$arm.serverlog
  stamp "$arm start"
  t0=$(date +%s)
  start "$arm" "$slog"
  model=$(wait_ready "$arm"); wr=$?
  if [ "$wr" -eq 2 ]; then stamp "FAIL $arm: engine exited while loading - see $slog"; stop_engines; continue; fi
  if [ "$wr" -ne 0 ]; then stamp "FAIL $arm: not ready after 900 s"; stop_engines; continue; fi
  stamp "$arm ready in $(( $(date +%s) - t0 ))s, model '$model'; GPU memory in use: VRAM $(( $(cat /sys/class/drm/card0/device/mem_info_vram_used) >> 20 )) MiB, GTT $(( $(cat /sys/class/drm/card0/device/mem_info_gtt_used) >> 20 )) MiB (offload evidence)"
  case "$arm" in
    LM|LC|HS|H21)
      if [ "$TRANSCRIPTS" = 1 ]; then
        mkdir -p "$RAW/transcripts"
        python3 "$REPO/tools/e163_model_proxy.py" --listen 8163 --upstream "$PORT" \
          --log-bodies "$RAW/transcripts/$arm.jsonl" >>"$RAW/transcripts/$arm-proxy.log" 2>&1 &
        PROXY_PID=$!
        for _ in $(seq 1 30); do python3 -c "import urllib.request;urllib.request.urlopen('http://127.0.0.1:8163/v1/models',timeout=3)" 2>/dev/null && break; sleep 1; done
        # 2026-11-16: a stale hand-started proxy held :8163, this one died on EADDRINUSE and the run went through the
        # stale one with no logging. Our proxy must be the one alive.
        if ! kill -0 "$PROXY_PID" 2>/dev/null; then stamp "FATAL $arm: transcript proxy did not start ($(tail -1 "$RAW/transcripts/$arm-proxy.log"))"; stop_engines; continue; fi
        stamp "$arm transcripts start (unscored diagnostic: $E163_TX_TASKS)"
        timeout 7200 "$REPO/var/tooluse-venv/bin/python3" "$REPO/tools/tooluse_harness_v2.py" --base-url http://127.0.0.1:8163 \
          --label "e163-tx-$arm" --only "$E163_TX_TASKS" --runs 3 --max-rounds 4 --max-tokens 65536 --thinking low \
          >>"$RAW/transcripts/$arm.log" 2>&1
        stamp "$arm transcripts: rc=$? $(tail -1 "$RAW/transcripts/$arm.log" | cut -c1-160)"
        kill "$PROXY_PID" 2>/dev/null
      elif [ "$SMOKE" = 1 ]; then
        stamp "$arm smoke (unscored)"; python3 "$REPO/tools/e163_smoke.py" --base "$URL" >"$RAW/$arm-smoke.jsonl" 2>&1
        stamp "$arm smoke rc=$? -> $RAW/$arm-smoke.jsonl"
      else
        mkdir -p "$RAW/$arm"; toff=kwargs; [ "$arm" = LM ] && toff=top
        if [ "$SKIP_SPEED" = 1 ]; then stamp "$arm speed: skipped (E163_SKIP_SPEED=1)"
        elif [ -s "$RAW/$arm/speed.json" ]; then stamp "$arm speed: already done, skipped"
        else
          stamp "$arm speed start"
          timeout 3600 python3 "$REPO/tools/e163_speed.py" --label "$arm" --base "$URL" --thinking-off "$toff" \
            --out "$RAW/$arm/speed.json" >>"$RAW/$arm/speed.log" 2>&1
          stamp "$arm speed: rc=$? $(tail -1 "$RAW/$arm/speed.log" | cut -c1-220)"
        fi
        if [ "${E154_PARITY:-0}" = 1 ]; then  # E194: temperature-0 outputs for an engine-vs-engine exact-match check
          if [ -s "$RAW/$arm/parity.jsonl" ] && [ "$(wc -l <"$RAW/$arm/parity.jsonl")" -ge 20 ]; then stamp "$arm parity: already done, skipped"
          else
            stamp "$arm parity start"
            timeout 1800 python3 "$REPO/tools/greedy_parity.py" --base "$URL" --out "$RAW/$arm/parity.jsonl" >>"$RAW/$arm/parity.log" 2>&1
            stamp "$arm parity: rc=$? $(tail -1 "$RAW/$arm/parity.log" | cut -c1-160)"
          fi
        fi
        if [ "$arm" = LM ]; then  # amendment 1: suites reach Loom through the model-field proxy
          python3 "$REPO/tools/e163_model_proxy.py" --listen 8163 --upstream "$PORT" >>"$RAW/LM/proxy.log" 2>&1 &
          PROXY_PID=$!
          for _ in $(seq 1 30); do python3 -c "import urllib.request;urllib.request.urlopen('http://127.0.0.1:8163/v1/models',timeout=3)" 2>/dev/null && break; sleep 1; done
          SUITE_PORT=8163 run_kw_suite "$arm"
          kill "$PROXY_PID" 2>/dev/null
        elif [ "$arm" = HS ]; then run_kw_suite "$arm"; fi
      fi ;;
    KFL|K22|K224)  # 2026-12-05 fix: KFL went to suites only, so E198's coding reference ran 0 tasks; now honours E196_PASSES
      for pass in ${E196_PASSES:-coding suites}; do
        case "$pass" in
          suites) run_kw_suite "$arm" ;;
          startup)  # upgrade gate (7 Dec): the engine's own startup lines, for comparing defaults between versions
            mkdir -p "$RAW/$arm"; podman logs "e154-$arm" 2>&1 | head -150 >"$RAW/$arm/startup.txt"; stamp "$arm startup lines saved ($(wc -l <"$RAW/$arm/startup.txt"))" ;;
          speed)  # upgrade gate: the same three-block speed probe as the other arms, explicit timeout (scout 7 Dec)
            mkdir -p "$RAW/$arm"
            [ -s "$RAW/$arm/speed.json" ] || timeout 5400 python3 "$REPO/tools/e195_speed.py" --label "$arm" --base "$URL" --model "$model" --timeout 1200 --out "$RAW/$arm/speed.json" >>"$RAW/$arm/speed.log" 2>&1
            stamp "$arm speed: $(tail -1 "$RAW/$arm/speed.log" | cut -c1-220)" ;;
          coding) mapfile -t extra < <(arm_args "$arm"); run_bank "$arm" "$model" "$URL/v1" "${extra[@]}" ;;
        esac
      done ;;
    KM|KX) run_kw_suite "$arm" ;;
    IQ|IM|IL|IC|TC|IO|TF|IF|UV|UP|I17|I17B|I17D|G4L|NNL|IML|Q48|Q44|Q4B|Q4N|Q48L|QLM|QLX|QAB|QOP|QO8|HQ4)
      mkdir -p "$RAW/$arm"; toff=kwargs; [ "$arm" = IL ] && toff=top  # IC uses kwargs like IQ/IM (A3 note 4)
      if [[ " G4L NNL IML Q48 Q44 Q4B Q4N QLM QLX QAB QOP QO8 HQ4 " == *" $arm "* ]] && [ ! -s "$RAW/$arm/speed.json" ]; then  # E196: same speed probe as the cloud (e195_speed, default thinking)
        stamp "$arm speed (e195_speed) start"
        timeout 3600 python3 "$REPO/tools/e195_speed.py" --label "$arm" --base "$URL" --model "$model" --out "$RAW/$arm/speed.json" >>"$RAW/$arm/speed.log" 2>&1
        stamp "$arm speed: rc=$? $(tail -1 "$RAW/$arm/speed.log" | cut -c1-220)"
      fi
      if [ "$arm" = Q4B ]; then  # E211 step 1: prove the adapter changes output before anything is scored
        [ -s "$RAW/$arm/lora-toggle.json" ] || timeout 2400 python3 "$REPO/tools/e211_lora_toggle.py" --base "$URL" --out "$RAW/$arm/lora-toggle.json" >>"$RAW/$arm/lora-toggle.log" 2>&1
        if grep -q '"applied": true' "$RAW/$arm/lora-toggle.json" 2>/dev/null; then ARM_PASSES_OVERRIDE=""; stamp "Q4B adapter check: applied"
        else ARM_PASSES_OVERRIDE=none; stamp "Q4B adapter check: NOT applied ($(tail -1 "$RAW/$arm/lora-toggle.log" 2>/dev/null | cut -c1-160)); nothing is scored for Q4B"; fi
      else ARM_PASSES_OVERRIDE=""; fi
      if [[ " G4L NNL IML Q48 Q44 Q4B Q4N Q48L QLM QLX QAB HQ4 " == *" $arm "* ]]; then  # E196: every pass in one window (each window costs a production restart)
        # E196 amendment 1 (owner 2026-12-02 12:45Z, "cut to what pairs best"): E196_PASSES orders the passes (default:
        # coding first, then suites); memory only when listed. IML runs E196_IML_SUITES only.
        if [ "$arm" = IML ]; then KW_SUITES="${E196_IML_SUITES:-l5 pr1 writing mt-l4 mt-long h6-date}" run_kw_suite "$arm"
        else
          for pass in ${ARM_PASSES_OVERRIDE:-${E196_PASSES:-coding suites}}; do
            case "$pass" in
              suites) run_kw_suite "$arm" ;;
              memory)
                stamp "$arm E170b memory bank start"
                timeout 14400 python3 "$REPO/tools/run_e170.py" --bank "$REPO/spikes/memory-tasks/bank_e170b.json" \
                  --out "$E172_MEMDIR" run --arm "$arm" --url "$URL/v1/chat/completions" --model "$model" >>"$RAW/$arm/memory.log" 2>&1
                stamp "$arm E170b memory: rc=$? $(tail -1 "$RAW/$arm/memory.log" | cut -c1-200)" ;;
              coding) mapfile -t extra < <(arm_args "$arm"); run_bank "$arm" "$model" "$URL/v1" "${extra[@]}" ;;
            esac
          done
        fi
        stop_engines; bank_arm "$arm"; continue
      fi
      if [ "${E172_SPEEDREDO:-0}" = 1 ]; then  # E172 A4: speed with thinking verifiably off; thinking-on files kept
        stamp "$arm speed (thinking off, A4) start"
        timeout 3600 python3 "$REPO/tools/e163_speed.py" --label "$arm" --base "$URL" --thinking-off "${E172_TOFF:-auto-off}" \
          --out "$RAW/$arm/speed-off.json" >>"$RAW/$arm/speed-off.log" 2>&1
        stamp "$arm speed (thinking off): rc=$? $(grep -h -E 'thinking-off probe|min-thinking: using' "$RAW/$arm/speed-off.log" | tail -1 | cut -c1-140)"
        stop_engines; bank_arm "$arm"; continue
      fi
      if [ -s "$RAW/$arm/speed.json" ]; then stamp "$arm speed: already done, skipped"
      else
        stamp "$arm speed start"
        timeout 3600 python3 "$REPO/tools/e163_speed.py" --label "$arm" --base "$URL" --thinking-off "$toff" \
          --out "$RAW/$arm/speed.json" >>"$RAW/$arm/speed.log" 2>&1
        stamp "$arm speed: rc=$? $(tail -1 "$RAW/$arm/speed.log" | cut -c1-220)"
      fi
      if [ "$E186_TOOLUSE" = 1 ]; then
        run_kw_suite "$arm"
      elif [ "$E172_MEMORY" = 1 ]; then
        stamp "$arm E170b memory bank start"
        timeout 14400 python3 "$REPO/tools/run_e170.py" --bank "$REPO/spikes/memory-tasks/bank_e170b.json" \
          --out "$E172_MEMDIR" run --arm "$arm" --url "$URL/v1/chat/completions" --model "$model" \
          >>"$RAW/$arm/memory.log" 2>&1
        stamp "$arm E170b memory: rc=$? $(tail -1 "$RAW/$arm/memory.log" | cut -c1-200)"
      else
        mapfile -t extra < <(arm_args "$arm")
        run_bank "$arm" "$model" "$URL/v1" "${extra[@]}"
      fi ;;
    *) [ "$arm" = HY ] && hy_speed
       mapfile -t extra < <(arm_args "$arm")
       run_bank "$arm" "$model" "$URL/v1" "${extra[@]}" ;;
  esac
  stop_engines
  bank_arm "$arm"
done
stamp "=== arms done: ${ARMS[*]} ==="
