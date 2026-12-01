# File: tools/greedy_parity.py
# Purpose: Send a fixed set of prompts at temperature 0 and record the exact outputs, so two engines can be compared.
# Project: sparkbench | Date: 2026-12-01
#
# Overview: E194 (results/e194-prereg.md). For each of PROMPTS, one non-streaming chat request with temperature 0,
# max_tokens 256, thinking off via chat_template_kwargs (Halogen's spelling, as tools/e163_speed.py --thinking-off
# kwargs). Writes one JSON line per prompt (id, text, finish_reason, completion_tokens). `--compare A B` scores two
# such files: exact-match count and, per mismatch, the first differing character offset. Stdlib only.
from __future__ import annotations

import argparse
import json
import sys
import time
import urllib.request
from pathlib import Path

PROMPTS = [
    "Explain in three sentences why a hash map lookup is usually O(1).",
    "Write a Python function that returns the n-th Fibonacci number iteratively.",
    "List five practical tips for writing a clear project status email.",
    "What is the difference between TCP and UDP? Answer in one short paragraph.",
    "Summarise the plot of Romeo and Juliet in four sentences.",
    "Convert 72 degrees Fahrenheit to Celsius and show the formula.",
    "Write a SQL query that returns the ten most recent orders from a table named orders with a created_at column.",
    "Give three arguments for and three against working from home.",
    "Explain what a Git rebase does, for someone who knows only commit and push.",
    "Draft a polite two-sentence reply declining a meeting invitation.",
    "What are the main causes of inflation? Use a numbered list.",
    "Write a bash one-liner that counts lines in every .py file under the current directory.",
    "Describe photosynthesis to a ten-year-old.",
    "Name the planets of the solar system in order from the Sun.",
    "Write a haiku about a server room at night.",
    "Explain the difference between precision and recall with a short example.",
    "What does the HTTP status code 429 mean, and how should a client respond?",
    "Write a regular expression that matches an ISO 8601 date like 2026-12-01.",
    "Give a one-paragraph overview of how vaccines train the immune system.",
    "Rewrite this sentence to be more concise: 'At this point in time we are not in a position to make a decision.'",
]


def served_model(base: str) -> str:
    with urllib.request.urlopen(f"{base}/v1/models", timeout=30) as r:
        data = json.load(r)["data"]
    if not data:
        raise RuntimeError(f"{base}/v1/models lists no model. hint: the server is not ready")
    return data[0]["id"]


def run(base: str, out: Path) -> None:
    model = served_model(base)
    t0 = time.monotonic()
    with out.open("w") as f:
        for i, p in enumerate(PROMPTS):
            body = {"model": model, "messages": [{"role": "user", "content": p}], "temperature": 0,
                    "max_tokens": 256, "stream": False, "chat_template_kwargs": {"enable_thinking": False}}
            req = urllib.request.Request(f"{base}/v1/chat/completions", data=json.dumps(body).encode(),
                                         headers={"Content-Type": "application/json"})
            with urllib.request.urlopen(req, timeout=300) as r:
                d = json.load(r)
            ch = d["choices"][0]
            rec = {"id": i, "text": ch["message"]["content"], "finish_reason": ch["finish_reason"],
                   "completion_tokens": d["usage"]["completion_tokens"]}
            f.write(json.dumps(rec) + "\n")
            f.flush()
            print(f"[{i + 1}/{len(PROMPTS)}] {rec['completion_tokens']} tokens, {time.monotonic() - t0:.0f}s", flush=True)


def compare(a: Path, b: Path) -> dict:
    ra = {r["id"]: r for r in map(json.loads, a.read_text().splitlines())}
    rb = {r["id"]: r for r in map(json.loads, b.read_text().splitlines())}
    if set(ra) != set(rb) or len(ra) != len(PROMPTS):
        raise ValueError(f"{a} has {len(ra)} ids, {b} has {len(rb)}; expected {len(PROMPTS)} each. "
                         "hint: a run was cut short - rerun it")
    diffs = []
    for i in sorted(ra):
        x, y = ra[i]["text"], rb[i]["text"]
        if x != y:
            k = next((j for j in range(min(len(x), len(y))) if x[j] != y[j]), min(len(x), len(y)))
            diffs.append({"id": i, "first_diff_char": k, "len_a": len(x), "len_b": len(y)})
    return {"n": len(ra), "exact": len(ra) - len(diffs), "mismatches": diffs}


def main() -> int:
    ap = argparse.ArgumentParser(description=__doc__ or "greedy parity",
                                 epilog="examples: greedy_parity.py --base http://127.0.0.1:8154 --out x.jsonl\n"
                                        "          greedy_parity.py --compare a.jsonl b.jsonl")
    ap.add_argument("--base", help="server base URL")
    ap.add_argument("--out", type=Path, help="JSONL output path")
    ap.add_argument("--compare", nargs=2, type=Path, metavar=("A", "B"), help="score two output files")
    a = ap.parse_args()
    if a.compare:
        print(json.dumps(compare(*a.compare), indent=1))
        return 0
    if not (a.base and a.out):
        ap.error("--base and --out are required unless --compare is given")
    run(a.base, a.out)
    return 0


if __name__ == "__main__":
    sys.exit(main())
