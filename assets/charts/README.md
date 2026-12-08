# Charts

Each chart comes as a light and a dark SVG, with the figures it draws as a CSV. They are rebuilt from the
raw records at every release by `tools/package_charts.py` in the sparkbench repository.

## coding-by-difficulty

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="coding-by-difficulty-dark.svg">
  <img src="coding-by-difficulty-light.svg" alt="coding-by-difficulty" width="720">
</picture>

Tasks solved by this office machine, Claude Sonnet and Claude Opus at three levels of coding difficulty. Everyday fixes, 15 tasks: this machine 15, Sonnet 15, Opus not run. Medium changes, 10 tasks: this machine 9, Sonnet 8, Opus 8. Hard changes, 10 tasks: this machine 9, Sonnet 10, Opus 10. Median minutes per task, everyday, medium and hard: this machine 9.9, 21.3 and 9.1; Sonnet 0.7, 2.5 and 3.3; Opus 5.3 (medium) and 6.8 (hard). One run per task.

Data: [coding-by-difficulty.csv](coding-by-difficulty.csv)

## engine-speed

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="engine-speed-dark.svg">
  <img src="engine-speed-light.svg" alt="engine-speed" width="720">
</picture>

The same model, Qwen4 35B, on two engines. Answering about a long document (32,000 tokens): 16.8 seconds on Halogen against 61.8 seconds on llama.cpp. A short question: 9.7 against 14.6 seconds. Writing speed on the short question: 115 against 52 tokens a second.

Data: [engine-speed.csv](engine-speed.csv)

## three-year-cost

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="three-year-cost-dark.svg">
  <img src="three-year-cost-light.svg" alt="three-year-cost" width="720">
</picture>

Estimated three-year cost at 5,000 document tasks a year, from July 2026 prices. This office machine: EUR 3,683, which is EUR 3,680 for the machine and about EUR 3 of electricity while working. Cloud services: EUR 85 to EUR 907 in fees, depending on the model. Idle power, support and checking time are not included.

Data: [three-year-cost.csv](three-year-cost.csv)

## hard-bank-reply-limit

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="hard-bank-reply-limit-dark.svg">
  <img src="hard-bank-reply-limit-light.svg" alt="hard-bank-reply-limit" width="720">
</picture>

Ten hard coding changes, one square per task. With replies capped at 8,192 tokens, this machine passed 5; 5 replies were cut off at the limit, and every cut task failed. With a 65,536-token budget it passed 9, with 0 replies cut off. Qwen4 on Halogen with the same budget passed 9. Claude Sonnet and Claude Opus passed 10 and 10.

Data: [hard-bank-reply-limit.csv](hard-bank-reply-limit.csv)

## document-wait

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="document-wait-dark.svg">
  <img src="document-wait-light.svg" alt="document-wait" width="720">
</picture>

Bar chart: time before the answer starts, by document length. About 1 second for a short document, 9 seconds for a long report, 36 seconds for a very long one. Follow-up questions on the same document start in under 0.2 seconds.

Data: [document-wait.csv](document-wait.csv)
