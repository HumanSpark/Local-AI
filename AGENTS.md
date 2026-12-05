# Local AI for a Small Firm

For AI coding agents. Humans read README.md and FINDINGS.md.

Research record of testing a consumer-grade mini-PC (AMD Ryzen AI Max+ 395, 128 GB memory) for professional office work: transcription, text synthesis, note-taking, language models for documents and coding. Tests local open-weights models, compares with cloud alternatives and frontier models, publishes all evidence. Plain-English results at humanspark.ai/local-ai/. This repository holds the full dataset: every test, finding, claim with status, and measurement records.

## Layout

- `README.md` - quick-start guide and what works best for each job
- `FINDINGS.md` - 209 numbered findings with evidence links and dates
- `claims.yml` - registry of all claims (26 current, 17 qualified, 18 historical, 3 superseded) with status
- `capabilities/` - what each model/job combination does well and where it falls short
- `results/` - experiment records (numbered up to E195), each with inputs, outputs, scores and metadata
- `tools/` - scoring scripts (verify-reproducible, e.g. `python3 tools/score_e162.py`)
- `tests/test_speakable.py` - voice output test suite
- `RELEASE-NOTES.md` - changes per release (r6.0 through r6.12)
- `FRONTIER.md` - comparison with closed models

## Run and test

Verify a published result (drafting comparison E162, r5.18):
```bash
git checkout r5.18
python3 tools/score_e162.py
git diff --exit-code results/e162/score.json && echo "score.json reproduced"
```

Run a speakable output test:
```bash
pytest tests/test_speakable.py
```

## Before you change things

- **This is a PUBLIC GitHub repository.** Never commit internal host names, IP addresses, tailnet names or private project references. Write as if any stranger will read it.
- Every claim carries a status (current, qualified, historical, superseded) and dates. Do not mark a claim complete without dating it and setting its status.
- Results are verified reproducible from saved records (scorer scripts rebuild scores, not re-run inference). Do not modify past results - note corrections in RELEASE-NOTES.md and add a new finding instead.
- Withheld material (verbose logs, private documents, coding tasks from private projects) is listed in `WITHHELD.md` with the reason - never attempt to add it.
- Each test run should name its track (Documents, Meetings, Drafting, Running it, Unattended work) and link its evidence in FINDINGS.md.
