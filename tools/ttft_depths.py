#!/usr/bin/env python3
# File: tools/ttft_depths.py
# Purpose: Time production's first streamed token at 2K/8K/16K/32K/64K-token documents, 3 repeats each (chart 4, r6.15).
# Project: sparkbench | Date: 2026-12-08
#
# Overview: Builds one prompt per (depth, repeat) from the E139 corpus with the production tokenizer, each starting at
# a different corpus offset so no request shares another's prefix (prefix cache would otherwise turn a repeat into a
# cache hit). Sends them smallest first with e163_speed.ask() (one client-side ruler: streamed, usage block required,
# thinking off via chat_template_kwargs as Halogen reads it, temperature 0, 64 generated tokens). Writes every
# request plus median and spread per depth to --out (JSON) and a CSV beside it. Read-only on production: it only
# sends chat requests. Juliet's chart 4 request, 8 Dec.

from __future__ import annotations

import argparse
import csv
import hashlib
import json
import statistics
import sys
import time
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "tools"))
import e139_prompts as e139  # noqa: E402  corpus, tokenizer path and question text
import e163_speed  # noqa: E402  the streaming ruler

DEPTHS = [2048, 8192, 16384, 32768, 65536]


def build(reps: int, tokenizer: str, shift: int = 0) -> list[dict]:
    from tokenizers import Tokenizer

    # sizes the prompts only; the reported prompt_tokens come from the server's usage block
    tok = Tokenizer.from_file(tokenizer)
    text = "\n\n".join((ROOT / p).read_text() for p in e139.CORPUS)
    enc = tok.encode(text, add_special_tokens=False)
    q = len(tok.encode(e139.QUESTION, add_special_tokens=False).ids)
    total = len(enc.ids)
    out = []
    for di, n in enumerate(DEPTHS):
        body_n = n - q
        if body_n >= total:
            raise SystemExit(f"corpus {total} tokens is shorter than depth {n}. hint: add a long doc to e139.CORPUS")
        for rep in range(reps):
            # distinct start per prompt -> distinct prefix -> no prefix-cache reuse between requests
            pos = (shift + rep * 9973 + di * 31337) % (total - body_n)
            prompt = text[enc.offsets[pos][0]: enc.offsets[pos + body_n - 1][1]] + e139.QUESTION
            out.append({
                "depth": n, "rep": rep, "corpus_start": pos,
                "content_tokens": len(tok.encode(prompt, add_special_tokens=False).ids),
                "sha256": hashlib.sha256(prompt.encode()).hexdigest()[:16], "text": prompt,
            })
    starts = [(p["depth"], p["corpus_start"]) for p in out]
    if len({s for _, s in starts}) != len(starts):
        raise SystemExit(f"two prompts share a start offset {starts}. hint: change the offset multipliers")
    return out


def main() -> int:
    ap = argparse.ArgumentParser(
        description="Time first streamed token at five document depths against one OpenAI-compatible server.",
        epilog="example: var/ft-venv/bin/python tools/ttft_depths.py --base http://127.0.0.1:8433 "
        "--out results/chart4/ttft-production.json",
    )
    ap.add_argument("--base", required=True)
    ap.add_argument("--reps", type=int, default=3)
    ap.add_argument("--max-tokens", type=int, default=64)
    ap.add_argument("--timeout", type=float, default=900.0)
    ap.add_argument("--out", required=True)
    ap.add_argument("--tokenizer", default="/opt/models/staging/halogen-qwen3.8-flash-next-v2/tokenizer/tokenizer.json")
    ap.add_argument("--shift", type=int, default=0,
                    help="corpus offset added to every start; change it per run or a repeat is a prefix-cache hit")
    a = ap.parse_args()

    prompts = build(a.reps, a.tokenizer, a.shift)
    model = e163_speed.served_model(a.base)
    rows, t0 = [], time.time()
    for i, p in enumerate(prompts, 1):
        print(f"{i}/{len(prompts)} depth {p['depth']} rep {p['rep']} ({p['content_tokens']} tok) "
              f"elapsed {time.time() - t0:.0f}s", flush=True)
        r = e163_speed.ask(a.base, model, p["text"], a.max_tokens, "kwargs", a.timeout)
        r.update({k: p[k] for k in ("depth", "rep", "corpus_start", "content_tokens", "sha256")})
        print(f"   prompt {r['prompt_tokens']} tok, ttft {r['ttft_s']} s, prefill {r['prefill_tps']} tok/s, "
              f"finish {r['finish_reason']}", flush=True)
        cached = (r.get("server_timings") or {}).get("cache_n") or r.get("cached_tokens") or 0
        if cached:
            raise SystemExit(f"request {i} reused {cached} cached tokens: not a cold read. "
                             "hint: rerun with a different --shift (8 Dec: a same-offset repeat hit cache on all 15)")
        rows.append(r)

    summary = {}
    for n in DEPTHS:
        v = [r["ttft_s"] for r in rows if r["depth"] == n]
        summary[n] = {"n": len(v), "median_ttft_s": round(statistics.median(v), 3),
                      "min": min(v), "max": max(v)}
    out = Path(a.out)
    out.parent.mkdir(parents=True, exist_ok=True)
    out.write_text(json.dumps({"base": a.base, "model": model, "max_tokens": a.max_tokens,
                               "thinking": "off (chat_template_kwargs)", "tokenizer": a.tokenizer, "shift": a.shift, "utc_start": time.strftime(
                                   "%Y-%m-%dT%H:%M:%SZ", time.gmtime(t0)), "summary": summary, "calls": rows},
                              indent=1))
    with out.with_suffix(".csv").open("w", newline="") as f:
        w = csv.writer(f)
        w.writerow(["depth_tokens", "rep", "prompt_tokens", "ttft_s", "prefill_tps", "finish_reason"])
        for r in rows:
            w.writerow([r["depth"], r["rep"], r["prompt_tokens"], r["ttft_s"], r["prefill_tps"], r["finish_reason"]])
    for n, s in summary.items():
        print(f"depth {n}: median ttft {s['median_ttft_s']} s (min {s['min']}, max {s['max']}, n {s['n']})")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
