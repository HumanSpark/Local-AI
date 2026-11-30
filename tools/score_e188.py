#!/usr/bin/env python3
# File: tools/score_e188.py
# Purpose: Score E188 (Unbound v3 on the E156 bank) from its per-task records against results/e188-prereg.md P1-P4.
# Project: sparkbench | Date: 2026-11-30
#
# Overview: Reads results/e188/raw/UV/<task>.json for every task in results/e156/bank.jsonl (interrupted attempts,
# saved as <task>.interrupted-*.json, are excluded, as is a record carrying an engine abort or killed mark). A task with no completed record is NOT
# RUN, never a fail. Computes pass_count, total and median wall_time, and the P4 shape (a failed task with stop_reason
# model-done under 300 s), prints a table and the four predictions, and with --json writes results/e188/score.json.
from __future__ import annotations

import argparse
import json
import re
import statistics
from pathlib import Path

PROD_PASS = 9  # E156 arm H (production), results/e156-results.md
PROD_WALL_S = 12_600  # 3.50 h, same source


def load(raw: Path, bank: Path) -> dict[str, dict | None]:
    ids = [json.loads(line)["id"] for line in bank.read_text().splitlines() if line.strip()]
    if not ids:
        raise ValueError(f"no tasks in {bank}. hint: check the bank path")
    out: dict[str, dict | None] = {}
    for tid in ids:
        f = raw / f"{tid}.json"
        if not f.exists():
            out[tid] = None
            continue
        text = f.read_text()
        # A pause leaves a record that looks finished: the engine abort reads as model-done (E188 task 5). Same test
        # as the runner's resume rule (tools/run_e154_arms.sh): such a record is an interruption, not a result.
        if re.search(r'"stop_reason": *"(killed|harness-error|no-terminal-record)"|"finish_reason": *"abort"', text):
            out[tid] = None
            continue
        out[tid] = json.loads(text)
    return out


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__, epilog="example: python3 tools/score_e188.py --json results/e188/score.json")
    ap.add_argument("--raw", default="results/e188/raw/UV")
    ap.add_argument("--bank", default="results/e156/bank.jsonl")
    ap.add_argument("--json", default=None, help="also write the scores as JSON")
    a = ap.parse_args()
    recs = load(Path(a.raw), Path(a.bank))
    run = {k: v for k, v in recs.items() if v is not None}
    per = {}
    for tid, r in run.items():
        per[tid] = {"passed": bool(r["passed"]), "status": r["status"], "stop_reason": r["stop_reason"],
                    "wall_s": round(float(r["wall_time"]), 1), "turns": r["turns"]}
        print(f"{tid:34s} {'PASS' if r['passed'] else 'fail':4s} {r['stop_reason']:14s} {r['wall_time']:7.0f} s  {r['turns']} turns")
    for tid in recs:
        if recs[tid] is None:
            print(f"{tid:34s} NOT RUN")
    walls = [p["wall_s"] for p in per.values()]
    passes = sum(p["passed"] for p in per.values())
    complete = len(run) == len(recs)
    quick_wrong = [t for t, p in per.items() if not p["passed"] and p["stop_reason"] == "model-done" and p["wall_s"] < 300]
    total = round(sum(walls), 1)

    def verdict(ok: bool) -> str:
        return ("HELD" if ok else "FALSIFIED") if complete else "UNSCORED (not all tasks run)"

    preds = {
        "P1 pass_count >= 6": verdict(passes >= 6),
        f"P2 pass_count < {PROD_PASS}": verdict(passes < PROD_PASS),
        f"P3 total wall_time < {PROD_WALL_S} s": verdict(total < PROD_WALL_S),
        "P4 >= 1 failed model-done under 300 s": verdict(bool(quick_wrong)),
    }
    print(f"\nrun {len(run)}/{len(recs)}  pass {passes}  total wall {total} s  median {statistics.median(walls) if walls else 0} s")
    for k, v in preds.items():
        print(f"{k}: {v}")
    if a.json:
        Path(a.json).write_text(json.dumps({
            "scorer": "tools/score_e188.py: pass = harness 'passed' per completed task record; interrupted attempts excluded",
            "arms": {"UV": {"pass_count": passes, "tasks": len(recs), "run": len(run), "wall_total_s": total,
                            "wall_median_s": statistics.median(walls) if walls else None,
                            "quick_wrong_finishes": quick_wrong, "per_task": per}},
            "predictions": preds}, indent=1) + "\n")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
