# What works best, by capability (r6.14)

Each row is one kind of job this machine was tested on, with the setup in production today and the best alternative found. Click a capability for why, what else was tried, and the experiments behind it, best results first. A setup is a model running on an engine (the software that runs it) with a setting; engines have [their own page](engines.md).

| Capability | What it means | In production | Best alternative |
|---|---|---|---|
| [Text and reasoning](text.md) | Answering questions, summarising and pulling facts from documents, everyday writing. | Qwen3.8-Flash-Next on Halogen | Qwen3.8-27B on Talus, Qwen4-35B-A3B (Halogen ht4) on Halogen |
| [Office tools](tool-use.md) | Calling office tools: create a document, send an email, look up a client. | Qwen3.8-Flash-Next on Halogen | Qwen4-35B-A3B (Halogen ht4) on Halogen |
| [Speech to text](speech-to-text.md) | Turning recordings into text. | Whisper large-v3-turbo on whisper.cpp | - |
| [Who said what](speaker-labelling.md) | Tagging each line of a transcript with who said it. | WeSpeaker + Silero, one enrolled speaker on WeSpeaker + Silero | - |
| [Memory](memory.md) | Keeping an assistant's notes about a person up to date without inventing or keeping rejected facts. | Qwen3.8-Flash-Next on Halogen | Inkling-2-Mini on llama.cpp |
| [Voice output](voice-output.md) | Reading text aloud in a natural voice (narration). | Chatterbox, voice cloned from VCTK speaker p239 on Chatterbox, Chatterbox, voice cloned from VCTK speaker p259 on Chatterbox | Kokoro bf_emma on Kokoro |
| [Images](images.md) | Generating and editing pictures from a description. | FLUX.1-schnell (Q4_0) on stable-diffusion.cpp | Qwen-Image-2.1 on diffusers on ROCm PyTorch |
| [Music](music.md) | Generating songs with sung lyrics. | nothing yet | ACE-Step 1.5 Turbo on audio.cpp |
| [Vision](vision.md) | Understanding images and scanned pages. | not yet tested | - |
| [Fine-tuning](fine-tuning.md) | Training a model on the box on your own examples. | nothing yet | - |
| [Coding agents](coding-agent.md) | Fixing and changing real software on its own, checked by each project's tests. | Qwen3.8-Flash-Next on Halogen | Qwen3.8-27B on Talus, Ornith 1.5 35B on llama.cpp, Qwen4-35B-A3B (Halogen ht4) on Halogen |

Engines: production runs on **Halogen**; the fallback is **HTR on vLLM** ([engines](engines.md)).

## Charts

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../assets/charts/coding-by-difficulty-dark.svg">
  <img src="../assets/charts/coding-by-difficulty-light.svg" alt="Chart: coding by difficulty" width="720">
</picture>

Data: [coding-by-difficulty.csv](../assets/charts/coding-by-difficulty.csv)

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../assets/charts/engine-speed-dark.svg">
  <img src="../assets/charts/engine-speed-light.svg" alt="Chart: engine speed" width="720">
</picture>

Data: [engine-speed.csv](../assets/charts/engine-speed.csv)

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../assets/charts/three-year-cost-dark.svg">
  <img src="../assets/charts/three-year-cost-light.svg" alt="Chart: three year cost" width="720">
</picture>

Data: [three-year-cost.csv](../assets/charts/three-year-cost.csv)
