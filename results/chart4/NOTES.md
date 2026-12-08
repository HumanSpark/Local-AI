# Chart 4: production time to first word by document length (Juliet, for r6.15)

## In plain English

**Chart data = run 4 (`ttft-production-r4.json`), 07:41:46Z-07:45:26Z 8 Dec, host clock.** Production (Qwen3.8
Flash-Next on Halogen 0.22.3, 127.0.0.1:8433, thinking off), three different documents per length, one at a time:
median time to first word 2K 1.17 s, 8K 4.47 s, 16K 8.75 s, 32K 17.52 s, 64K 35.51 s. Every length within 4% across
its three documents, reading at 1,766-1,875 tok/s (server timings), cache_n 0 on all 15, and the speech gateway used
0 CPU seconds during the run (`chatterbox-cpu-r4.log`). Reading speed is flat from 2K to 64K, so waiting time grows in
proportion to document length: about 1 s per 1,850 tokens.

Earlier runs, kept, not charted:

- Run 1 (07:13:31Z, `ttft-production.json`): same 1,850 tok/s ceiling but 7 of 15 requests slower (869-1,702 tok/s).
  Halogen had restarted at about 07:09; no gateway traffic (router, 8402/8411 logs). Likely warm-up; not proven.
- Run 2 (07:36Z, `ttft-production-r2.json`): INVALID as a cold read. It re-sent run 1's documents and Halogen still
  held all 15 in its prompt cache (cache_n = full length, 0.10-0.17 s). Useful side fact: a second question on a
  document production has already read starts answering in under 0.2 s, even at 64K. The tool now refuses any
  request with cached tokens and takes `--shift` to vary the documents.
- Run 3 (07:36:43Z, `ttft-production-r3.json`): 6 of 15 slow (535-743 tok/s). The workshop speech render (chatterbox,
  same GPU, started about 07:20Z; 622 CPU s by 07:41Z) most likely overlapped it; the idle check caught a gap.

Lesson: on a shared GPU a timing run needs a concurrent activity log of the other GPU users, not a single idle check
before it starts.

Run 1 ended before the 07:20Z workshop speech render, so no overlap with that GPU job.
Every answer stopped at the 64-token cap by design (finish "length"); only the first token is measured.

Files: `ttft-production.json` (every request, with server timings), `ttft-production.csv`, `run.log`.
Tool: `tools/ttft_depths.py` (prompts from the E139 corpus, distinct start offset per request).
