<!--
# File: docs/qwen4-own-build.md
# Purpose: How we make our own Qwen4-35B-A3B build from Qwen's original weights, with the options and our recommendation for each.
# Project: sparkbench | Date: 2026-12-05
#
# Overview: Owner 2026-12-05: "Tell me about creating our own qwen 4 build ... explain the process in simple language",
# then "Include options and recommendations ... document this in docs". Plain English first, then the steps, the
# choices with a recommendation each, the risks, and the commands outline. Evidence: scouting/qwen4-own-build/REPORT.md
# (every figure there was re-checked against the primary source on 2026-12-05). Queue row: docs/TEST-QUEUE.md row M.
-->

# Our own Qwen4 build

## In plain English

Qwen publishes Qwen4 as one large full-precision set of files: 113.6 GB, Apache-2.0, free to download. That is too big
and slow to run as it is, so someone shrinks it. Every Qwen4 file we have tested so far was shrunk by ggml-org. Making
our own build means we do the shrinking ourselves, with the llama.cpp tools already on benchhost.

Two reasons to do it. First, quality: ggml-org's 8-bit and 4-bit files were made **without a calibration step**, and on
the previous Qwen generation the same 4-bit size lost twice as much quality under one group's recipe as another's. A
calibrated build of our own may beat the file we run now. Second, provenance: no third party sits between Qwen and our
results.

The build runs on llama.cpp (and possibly AMD's Loom engine). It will **not** run on Halogen, which opens Flash-Next
files only.

## The steps

1. **Download** Qwen/Qwen4-35B-A3B (33 files, 113,646,722,552 bytes, BF16). About 30-35 min at the 4 Dec speed.
2. **Convert** to llama.cpp's file format (GGUF) at full precision. Three runs: the main model, the speed-up add-on
   (MTP, `--mtp`) and the image-reading part (`--mmproj`). CPU only.
3. **Make an 8-bit build** (Q8_0, ~59 GB). This is also the model the calibration step runs on.
4. **Calibrate** (an "importance matrix"): run a sample of text through the 8-bit build on the GPU and record which
   weights matter most.
5. **Make the smaller builds** (4-bit and others), using that record to keep the important weights more precise.
6. **Check quality**: compare each build's word-by-word predictions with the full-precision model's (a "KL divergence"
   score; lower is closer to the original). Then run the everyday-fixes coding test (E154) on the best one.
7. **Clean up**: delete the downloaded originals and the full-precision GGUF (both re-creatable); keep the builds and
   the calibration record, with sha256s in manifests/MANIFEST.md.

## Options and recommendations

### 1. Which sizes to build

| Option | Size | What it buys | |
|---|---|---|---|
| **A. 8-bit + calibrated 4-bit** | 59 + ~36 GB | 8-bit is the quality reference and the calibration base; 4-bit is the production candidate | **Recommended** |
| B. Add 6-bit (Q6_K) | +~45 GB | a middle point; only useful if 4-bit loses clearly and 8-bit is too slow | later, if needed |
| C. Add IQ4_XS / mixed "dynamic" sizes | ~30-35 GB | smaller and possibly faster; more recipe work | later, if 4-bit holds |

Why A: 4-bit is the size we would actually serve, and 8-bit is what we score it against. Sizes cost disk and test
time, so add B or C only when a result asks for them.

### 2. Calibration text

| Option | What it is | |
|---|---|---|
| A. None | same recipe as ggml-org's current files | the control we already have |
| **B. Generic public set** | bartowski's v6 calibration set (prose, code, chat and tool calls), the community standard | **Recommended first** |
| C. Our own public text | our published blog posts, guides and public code, matched to our real work | **Recommended second, as a comparison** |
| D. Private corpus | the LoRA corpus or client material | **Not allowed**: the corpus never leaves its rules, and a calibrated file would carry its imprint |

Why B then C: B is the safe, widely used choice. C is an open question: nobody has published whether calibrating on
your own kind of work beats a generic set. B against C on the same KLD test answers it, at the cost of one extra
4-bit build (~1 h). Use only public material for C (the "could be on our website" rule).

### 3. What the calibration step runs on

| Option | Memory | |
|---|---|---|
| **A. Our 8-bit build on the GPU** | ~59 GB, under the ~60 GiB wedge line | **Recommended** |
| B. Full-precision GGUF on the GPU | ~106 GiB | **Not allowed unattended**: well over the size that has wedged this box (F193) |
| C. Full precision on the CPU only | no GPU risk | slow (hours); only if A's results look odd |

Why A: calibrating from an 8-bit model is common practice and the difference from full precision is small at
that size. It keeps the GPU under the wedge line.

### 4. llama.cpp version

| Option | |
|---|---|
| **A. Update to current master, protect the small control tensors by hand** (`--tensor-type` for `ssm_beta`, `ssm_alpha`, `ple_conv1d`, `hc_*`, as ggml-org did) | **Recommended** |
| B. Wait for fix PR #33685 to merge | cleaner, but no date |
| C. Use our current build `59b716523` | 32 updates behind, misses the speed-up add-on fix (#33778) |

Why A: it picks up the fixes now and copies the protection the open PR would add. If #33685 merges later, rebuild the
4-bit file and compare; that costs about an hour.

### 5. Quality bar before it goes further

| Option | |
|---|---|
| **A. KLD first, then the coding test** | **Recommended**: cheap and objective. A clearly lower KLD than ggml-org's 4-bit earns E154 |
| B. Straight to the coding test | slower, and 15/15 is already the ceiling, so it cannot separate two good builds |

Go/no-go: our calibrated 4-bit needs a clearly lower KLD than ggml-org's 4-bit (beyond run-to-run spread) **and** 15/15 on
E154 to replace it as the Qwen4 candidate. A production switch still follows the standing rule: only if it is
materially better than Flash-Next on Halogen.

### 6. Other engines

| Option | |
|---|---|
| **A. llama.cpp only for now** | **Recommended** |
| B. Also port to AMD Loom with `loom-port` | check first whether it accepts Qwen4; do it if the 4-bit build wins |
| C. Halogen | not possible: Halogen opens Flash-Next files only |

## Risks and limits

- **Memory**: never load the full-precision file on the GPU (option 3B). Builds over ~60 GiB follow docs/memory-edge-deadlock.md.
- **Disk**: peak ~323 GB (source 113.6 + full-precision GGUF ~114 + 8-bit 59 + 4-bit 36). Keep 60 GiB free; 504 GB was
  free on 5 Dec 09:07Z. Delete the source and the full-precision GGUF once the builds are hashed.
- **Known llama.cpp bug** (#33743): `reasoning_effort=off` returns HTTP 500 on Qwen4. Our tests use low or default, not off.
- **Unmeasured**: how long convert, calibrate and shrink take on this chip. We time each step and record it here.

## Cost

About half a day, mostly unattended: download ~35 min, convert and shrink on the CPU (time unmeasured), calibration on
the GPU (time unmeasured), KLD checks ~30 min, E154 ~40 min.

## Commands outline (filled in with exact commands when run)

```
convert_hf_to_gguf.py <src> --outtype bf16 --outfile qwen4-bf16.gguf     # plus --mtp and --mmproj runs
llama-quantize qwen4-bf16.gguf qwen4-Q8_0.gguf Q8_0
llama-imatrix -m qwen4-Q8_0.gguf -f <calibration.txt> -o qwen4.imatrix
llama-quantize --imatrix qwen4.imatrix --tensor-type <protected tensors> qwen4-bf16.gguf qwen4-Q4_K_M-imx.gguf Q4_K_M
llama-perplexity --kl-divergence ...                                     # against the full-precision logits
```

## Decision: abliteration (owner 2026-12-05)

Not building our own. We use the abliterated Qwen4 we already have: bartowski's OpenUncensored Qwen4-35B-A3B Q4_K_M
(arm QAB, E199; sha256 and gate result in manifests/MANIFEST.md). The other options (own abliteration from the BF16
download, run-time control vectors, fine-tune) are parked; revisit only if QAB proves unsuitable.
