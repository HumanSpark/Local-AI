#!/usr/bin/env python3
# File: results/e195/score_all.py
# Purpose: One table of every E195 arm across all instruments (speed, tool use, memory, knowledge work, coding, spend).
# Project: sparkbench | Date: 2026-12-02
#
# Overview: Reads the raw outputs each runner already wrote - speed.json (median SHORT first-answer token), tool-use
# E33 files (mean success), memory score.json (update exact), knowledge-work suite logs (correct items per suite, the
# runners' own per-item lines), coding task files (passed / run / budget-stopped) and every ledger (cost_usd). An
# absent output prints "-" (not run yet), never 0. --md prints a markdown table; default is the same as plain text.
from __future__ import annotations

import argparse
import glob
import json
import os
import re

R = "/home/bench/sparkbench"
ARMS = [  # arm, plain name, $/M out at the pinned host
    ("NL", "Nemotron 3.5 Lightning", 0.16), ("G4", "Gemma 4 26B", 0.18), ("HF", "Hunyuan 4 Flash", 0.20),
    ("GF", "GLM 5.3 Flash", 0.50), ("GO", "gpt-oss-120b", 0.60), ("MF", "MiniMax M3.1 Flash", 0.60),
    ("DF", "DeepSeek V4.1 Flash", 1.20), ("Q27", "Qwen3.8 27B", 3.00), ("G53", "GLM 5.3", 4.40),
    ("K3", "Kimi K3 (reference)", 15.00),
    ("GO20", "gpt-oss-20b", 0.09), ("Q9", "Qwen3.5 9B", 0.12), ("IM2", "Inkling-2-Mini", 0.15),
    ("DV4", "DeepSeek V4 Flash", 0.14), ("LF", "Ling 3.0 Flash", 0.18), ("NN", "Nemotron 3 Nano 30B", 0.24),
    ("IS2", "Inkling-2-Small", 0.25), ("MMF", "MiMo V2.6 Flash", 0.28), ("NS", "Nemotron 3 Super 120B", 0.32),
    ("Q36", "Qwen3.6 35B", 0.40), ("Q38F", "Qwen3.8 Flash", 0.50), ("MMP", "MiMo V2.6 Pro", 0.78),
    ("MM3", "MiniMax M3", 0.88), ("DV4P", "DeepSeek V4 Pro", 2.08), ("Q397", "Qwen3.5 397B", 3.00),
    ("ML4", "Mistral Large 4", 2.10), ("HY4", "Hunyuan 4", 2.50), ("NU", "Nemotron 3 Ultra", 2.15),
    ("ERGO", "Amazon Ergo", 3.00),
]
SUITES = ["l5", "pr1", "writing", "mt-l4", "mt-long", "h6-date"]


def jload(p: str):
    return json.load(open(p)) if os.path.exists(p) else None


def speed(arm: str) -> str:
    for d in (f"{R}/results/e195/raw/{arm}", f"{R}/results/e195/r3/{arm}"):
        s = jload(f"{d}/speed.json")
        if s and s["summary"]["SHORT"]["ttft_answer_s"]:
            return f"{s['summary']['SHORT']['ttft_answer_s']['median']:.1f}"
    return "-"


def tooluse(arm: str) -> str:
    t = jload(f"{R}/results/tool-use/E33-results-e195-{arm}.json")
    if not t or len(t["results"]) < 36:
        return "-"
    return f"{sum(x['success_rate'] for x in t['results']) / len(t['results']):.2f}"


def memory(arm: str, sc: dict) -> str:
    a = sc.get("arms", {}).get(arm)
    if not a or a["update"]["tasks"] < 20:
        return "-"
    return str(a["update"]["exact"])


def kw(arm: str, suite: str) -> str:
    for d in (f"{R}/results/e195/kw/{arm}", f"{R}/results/e195/r3/{arm}"):
        log, out = f"{d}/{suite}.log", f"{d}/{suite}.json"
        if not (os.path.exists(log) and os.path.exists(out)):
            continue
        items, cut, tot = {}, {}, 0
        for line in open(log):
            m = re.match(r"\s*\[\s*(\d+)/(\d+)\]\s+(.*)", line)
            if m:
                words = m.group(3).split()[:4]
                items[int(m.group(1))] = "correct" in words
                cut[int(m.group(1))] = "truncated" in words  # cut off at max_tokens: not a miss (E160 rule)
                tot = int(m.group(2))
        if items:
            n_cut = sum(cut.values())
            return f"{sum(items.values())}/{tot}" + (f" ({n_cut} cut off)" if n_cut else "")
    return "-"


def coding(arm: str, bank: str = "e154") -> tuple[str, str]:
    fs = [f for f in glob.glob(f"{R}/results/e195/coding/{bank}/{arm}/*.json") if ".interrupted-" not in f]
    if not fs:
        return "-", ""
    rs = [json.load(open(f)) for f in fs]
    p = sum(1 for r in rs if r.get("passed") is True)
    stopped = sum(1 for r in rs if r.get("status") == "budget-exhausted")
    return f"{p}/{15 if bank == 'e154' else 10}", (f" ({stopped} cap-stopped)" if stopped else "")


def spend(arm: str) -> float:
    tot = 0.0
    for f in glob.glob(f"{R}/results/e195/**/*.jsonl", recursive=True):
        if "/ledger" in f and (os.path.basename(f) == f"{arm}.jsonl" or os.path.basename(f) == f"{arm}-mtlong.jsonl"):
            tot += sum(json.loads(x)["cost_usd"] for x in open(f) if x.strip())
    return tot


def main() -> int:
    ap = argparse.ArgumentParser(description="E195 all-instrument table", epilog="example: score_all.py --md")
    ap.add_argument("--md", action="store_true")
    ap.parse_args()
    sc = jload(f"{R}/results/e195/memory/score.json") or {}
    hdr = ["Model", "$/M out", "Answer s", "Tool use", "Memory /20", *SUITES, "Coding /15", "Hard /10", "Spend $"]
    print("| " + " | ".join(hdr) + " |")
    print("|" + "---|" * len(hdr))
    total = 0.0
    for arm, name, price in ARMS:
        c, note = coding(arm)
        h, _ = coding(arm, "e167")
        s = spend(arm)
        total += s
        row = [name, f"{price:.2f}", speed(arm), tooluse(arm), memory(arm, sc), *[kw(arm, x) for x in SUITES],
               c + note, h, f"{s:.2f}" if s else "-"]
        print("| " + " | ".join(row) + " |")
    # The table rows leave out the pair-only arms (QC30, QCN, QC30S, QCNS, L32: $3.00 on 2026-12-03), so the total
    # is summed over every ledger file, not over the rows.
    import pathlib
    allspend = sum(json.loads(ln)["cost_usd"] for f in glob.glob(str(pathlib.Path(__file__).parent / "**/*.jsonl"), recursive=True)
                   if "/ledger" in f for ln in open(f) if ln.strip())
    print(f"\nSpend in the rows above: ${total:.2f}. Total E195 spend, all ledgers (includes pair-only arms): ${allspend:.2f}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
