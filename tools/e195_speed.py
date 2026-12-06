#!/usr/bin/env python3
# File: tools/e195_speed.py
# Purpose: Time a cloud model as a user would meet it (default thinking on), through tools/cloud_proxy.py, with repeats.
# Project: sparkbench | Date: 2026-12-01
#
# Overview: E195 (results/e195-prereg.md). tools/e163_speed.py measures thinking-OFF decode and refuses a model whose
# thinking cannot be disabled - most OpenRouter hosts refuse the switch ("Reasoning is mandatory"). A backup is used in
# its default mode, so this times exactly that. Three blocks x --reps: SHORT (a ~300-word answer, no document), DOC8K
# and DOC32K (a slice of public Local-AI FINDINGS.md, about 8K / 32K tokens by a 3.4 chars/token estimate, then a
# 150-word summary request). Each repeat uses a different, non-overlapping slice, so a provider's prompt cache cannot
# serve a repeat. Per call, from the stream: ttft_any_s (first reasoning or answer token), ttft_answer_s (first answer
# token: what the user waits for), wall_s, usage tokens (the provider's count, authoritative; the char estimate only
# sizes the slice), out_tps = completion_tokens / (wall - ttft_any). Summary: median, min, max per block and field.
# Prompt text is public (github.com/HumanSpark/Local-AI), so nothing private goes to the cloud.

from __future__ import annotations

import argparse
import json
import statistics
import sys
import time
import urllib.request
from pathlib import Path

CORPUS = Path("/home/bench/Local-AI/FINDINGS.md")
CHARS_PER_TOKEN = 3.4
SHORT_PROMPTS = [
    "Explain in about 300 words how a spreadsheet differs from a database, for a small-business owner.",
    "Explain in about 300 words what a VPN does and when a small business needs one.",
    "Explain in about 300 words the difference between a backup and a sync service, for a small-business owner.",
]
ASK = "\n\n---\nSummarise the three most important findings in the text above in about 150 words."


def call(base: str, prompt: str, max_tokens: int, timeout: float, model: str = "x") -> dict:
    body = {
        "model": model,  # Loom 404s on a name it does not serve (E199 P3); llama.cpp and the proxy ignore it
        "messages": [{"role": "user", "content": prompt}],
        "max_tokens": max_tokens,
        "stream": True,
        "stream_options": {"include_usage": True},
    }
    req = urllib.request.Request(
        f"{base}/v1/chat/completions",
        data=json.dumps(body).encode(),
        headers={"Content-Type": "application/json"},
    )
    t0 = time.time()
    t_any = t_ans = None
    usage = provider = finish = None
    answer_chars = reasoning_chars = 0
    with urllib.request.urlopen(req, timeout=timeout) as r:
        for line in r:
            s = line.strip()
            if not s.startswith(b"data: ") or s == b"data: [DONE]":
                continue
            ch = json.loads(s[6:])
            if "error" in ch:
                raise RuntimeError(
                    f"stream error {ch['error']}. hint: read the proxy log for the upstream message"
                )
            provider = ch.get("provider") or provider
            if ch.get("usage"):
                usage = ch["usage"]
            for c in ch.get("choices") or []:
                d = c.get("delta") or {}
                rs = d.get("reasoning") or d.get("reasoning_content") or ""
                ct = d.get("content") or ""
                now = time.time()
                if (rs or ct) and t_any is None:
                    t_any = now
                if ct and t_ans is None:
                    t_ans = now
                reasoning_chars += len(rs)
                answer_chars += len(ct)
                finish = c.get("finish_reason") or finish
    wall = time.time() - t0
    if usage is None or t_any is None:
        raise RuntimeError(
            f"no usage chunk or no token from {base} (usage={usage!r}). hint: the proxy sets usage.include on streams"
        )
    gen = wall - (t_any - t0)
    return {
        "provider": provider,
        "finish_reason": finish,
        "prompt_tokens": usage["prompt_tokens"],
        "completion_tokens": usage["completion_tokens"],
        "reasoning_tokens": (usage.get("completion_tokens_details") or {}).get(
            "reasoning_tokens"
        ),
        "cost_usd": usage.get("cost"),
        "ttft_any_s": round(t_any - t0, 3),
        "ttft_answer_s": round(t_ans - t0, 3) if t_ans else None,
        "wall_s": round(wall, 3),
        "out_tps": round(usage["completion_tokens"] / gen, 2) if gen > 0 else None,
        "answer_chars": answer_chars,
        "reasoning_chars": reasoning_chars,
    }


def main() -> int:
    ap = argparse.ArgumentParser(
        description="E195 cloud speed probe: default-thinking timings through cloud_proxy, repeated.",
        epilog="example: tools/e195_speed.py --label GLMF --base http://127.0.0.1:8195 --out results/e195/raw/GLMF/speed.json",
    )
    ap.add_argument("--label", required=True)
    ap.add_argument("--base", default="http://127.0.0.1:8195")
    ap.add_argument("--out", required=True, type=Path)
    ap.add_argument("--reps", type=int, default=3)
    ap.add_argument("--model", default="x", help="model name sent in the request (Loom needs the served name)")
    ap.add_argument(
        "--max-tokens",
        type=int,
        default=8192,
        help="covers default reasoning plus the answer",
    )
    ap.add_argument("--timeout", type=float, default=600.0)
    a = ap.parse_args()
    text = CORPUS.read_text()
    n8, n32 = int(8192 * CHARS_PER_TOKEN), int(32768 * CHARS_PER_TOKEN)
    need = a.reps * (n8 + n32)
    if len(text) < need:
        raise SystemExit(
            f"{CORPUS} has {len(text)} chars, need {need}. hint: lower --reps"
        )
    jobs, pos = [], 0
    for i in range(a.reps):
        jobs.append(("SHORT", i, SHORT_PROMPTS[i % len(SHORT_PROMPTS)]))
    for i in range(a.reps):
        jobs.append(("DOC8K", i, text[pos : pos + n8] + ASK))
        pos += n8
    for i in range(a.reps):
        jobs.append(("DOC32K", i, text[pos : pos + n32] + ASK))
        pos += n32
    calls = []
    for k, (block, rep, prompt) in enumerate(jobs, 1):
        t = time.strftime("%H:%M:%SZ", time.gmtime())
        print(f"[{a.label}] {t} {k}/{len(jobs)} {block} rep {rep} start", flush=True)
        rec = {
            "block": block,
            "rep": rep,
            **call(a.base, prompt, a.max_tokens, a.timeout, a.model),
        }
        print(f"[{a.label}] {block} rep {rep}: {json.dumps(rec)}", flush=True)
        calls.append(rec)
    summary = {}
    for block in ("SHORT", "DOC8K", "DOC32K"):
        rows = [c for c in calls if c["block"] == block]
        summary[block] = {}
        for f in (
            "ttft_any_s",
            "ttft_answer_s",
            "wall_s",
            "out_tps",
            "prompt_tokens",
            "completion_tokens",
        ):
            v = [r[f] for r in rows if r[f] is not None]
            summary[block][f] = (
                {
                    "median": statistics.median(v),
                    "min": min(v),
                    "max": max(v),
                    "n": len(v),
                }
                if v
                else None
            )
    a.out.parent.mkdir(parents=True, exist_ok=True)
    a.out.write_text(
        json.dumps(
            {
                "label": a.label,
                "corpus": str(CORPUS),
                "calls": calls,
                "summary": summary,
            },
            indent=1,
        )
    )
    print(
        f"[{a.label}] done: {json.dumps({b: summary[b]['wall_s'] for b in summary})}",
        flush=True,
    )
    return 0


if __name__ == "__main__":
    sys.exit(main())
