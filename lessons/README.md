423d0bd docs: Juliet repo lessons page draft (lessons/README.md) - the ten lessons, each with links to its findings and results; every path checked against the r6.13 package
# Lessons from six months of testing

From July to December I tested one small office computer and logged 215 findings. These are the ten things I'd want a business owner to know, with what changed my mind along the way.

The same ten lessons are on the website at [humanspark.ai/local-ai/lessons](https://humanspark.ai/local-ai/lessons/). Each one here links to the findings and results behind it. Status words follow the six used across this record (Current, Qualified, Superseded, Withdrawn, Historical, Open); see the [findings index](../FINDINGS.md#findings-index).

## 1. The software matters as much as the model

Most talk about AI is about which model is best. On my machine, the program a model runs on (the engine), how it's set up and how it's tested changed my results as much as switching models did.

On one engine the same model answered a question about a long document in 17 seconds; on another it took 62. One setting, left off in how I started an engine, made it re-read the whole conversation at every step. Switched on, ten medium-sized coding changes took 1.4 hours instead of 5.6, and it passed seven of them against eight before, which on ten tasks is noise. And a cloud service that left a model's thinking switched off made it score 17 out of 24 on documents, against 23 with thinking on.

So choose the model and the engine together, and check the default settings. I saw signs of this in July, but it took until December to see it was the main lesson.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../assets/charts/engine-speed-dark.svg">
  <img src="../assets/charts/engine-speed-light.svg" alt="Chart: engine speed" width="720">
</picture>

**Evidence:** [F214](../FINDINGS.md#f214) · [E203](../results/e203-results.md) · [F180](../FINDINGS.md#f180) · [F209](../FINDINGS.md#f209) · [F205](../FINDINGS.md#f205) · [F211](../FINDINGS.md#f211) · [F215](../FINDINGS.md#f215) · [E153](../results/e153-results.md) · [E189](../results/e189-results.md) · [E196](../results/e196-results.md) · [E203](../results/e203-results.md)

## 2. A small office computer handles everyday confidential work

It answers questions from your own documents: 25 of 26 right on my test pack. Its one miss was a figure the documents never gave, which it worked out instead of saying it wasn't there. It uses office tools like writing a document or adding a reminder, transcribes calls, and tells me apart from the other speakers on 97% of lines. Every night it updates the notes my AI assistant keeps about the people I work with.

The work stays in the building as long as everything the job touches runs there too: the model, the tools, the file storage and the backups. One figure to treat with care: "28 times faster than real time" for transcription came from a short clip, so it's a best case.

**Evidence:** [F192](../FINDINGS.md#f192) · [F74](../FINDINGS.md#f74) · [F38](../FINDINGS.md#f38) · [F46](../FINDINGS.md#f46) · [F44](../FINDINGS.md#f44) · [F196](../FINDINGS.md#f196) · [E165](../results/e165-results.md) · [E170](../results/e170-results.md)

## 3. Client-ready writing still belongs to the best cloud model

A local model writes a decent first draft. I gave ten client-style jobs for fictional firms to my local model and to cloud models, and two AI judges from different companies, Grok 4.7 and Kimi K3.1 Pro, compared each pair without knowing which model wrote which. The best cloud model won almost every comparison, and the best open models lost too.

When the local draft lost, it was usually because it promised something the notes didn't support. It told one client their timetable would fit a deadline the notes never said it would fit, and promised an angry customer a follow-up nobody had offered. It didn't make up figures. So that's the thing to check. Training it on my own examples changed its tone, not whether I'd send the draft.

**Evidence:** [F189](../FINDINGS.md#f189) · [F130](../FINDINGS.md#f130) · [F37](../FINDINGS.md#f37) · [F35](../FINDINGS.md#f35) · [E162](../results/e162-results.md) · [E197](../results/e197-results.md)

## 4. On cost alone the cloud wins; what you buy is control

Local jobs carry no per-use fee from a provider. But at 5,000 document tasks a year, my July 2026 estimate came to about EUR 3,683 locally over three years, mostly the machine, against EUR 85 to EUR 907 in cloud fees. The local figure includes the hardware and its electricity while working, not idle power, support or the time people spend checking.

So I wouldn't buy it to save money. I'd buy it when keeping the work, and the data, in your own office is worth paying for.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../assets/charts/three-year-cost-dark.svg">
  <img src="../assets/charts/three-year-cost-light.svg" alt="Chart: three year cost" width="720">
</picture>

**Evidence:** [the cost model](../tools/cost_model.py) · [claims: cost](../claims.md)

## 5. It's slower, so give it the work that can wait

The cloud answers in seconds. My machine takes about 5.5 seconds to start answering about a 6,000-word document, and about 22 seconds for a 24,000-word one. On coding it takes many times longer than the cloud.

That's fine for work that can run overnight or in a queue. It's not what you want for a client on the phone.

**Evidence:** [F181](../FINDINGS.md#f181) · [F136](../FINDINGS.md#f136) · [E177](../results/e177-results.md) · [E154](../results/e154-results.md)

## 6. A correct-looking answer isn't proof

Check the work itself, never the signal that says it worked.

A model can cite the right passage and still give the wrong answer. A coding tool said "done" whether or not it had changed anything. Image tools reported success on a completely black image. One model declared a six-step plan complete after doing one step.

**Evidence:** [F79](../FINDINGS.md#f79) · [F113](../FINDINGS.md#f113) · [F152](../FINDINGS.md#f152) · [F158](../FINDINGS.md#f158) · [F102](../FINDINGS.md#f102) · [F121](../FINDINGS.md#f121)

## 7. Coding: everyday fixes yes, medium changes comparable, hard changes nine of ten

On fifteen everyday fixes to my own software, the local model solved everything Claude Sonnet solved. It took about fifteen times as long, but there's no charge per fix, so it can work through a queue overnight.

On ten medium-sized changes, the best local setup solved nine, and Claude Sonnet and Opus solved eight each. On ten tasks, that's comparable.

On ten hard, multi-file changes, the local model solved nine, against ten for Claude. I'd published five of ten earlier, but my own limit on how much the model could write had cut those answers short. Every answer cut at the limit failed, and the same tasks pass with the limit raised.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../assets/charts/coding-by-difficulty-dark.svg">
  <img src="../assets/charts/coding-by-difficulty-light.svg" alt="Chart: coding by difficulty" width="720">
</picture>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../assets/charts/hard-bank-reply-limit-dark.svg">
  <img src="../assets/charts/hard-bank-reply-limit-light.svg" alt="Chart: hard bank reply limit" width="720">
</picture>

**Evidence:** [F181](../FINDINGS.md#f181) · [F183](../FINDINGS.md#f183) · [F194](../FINDINGS.md#f194) · [F204](../FINDINGS.md#f204) · [E154](../results/e154-results.md) · [E156](../results/e156-results.md) · [E167](../results/e167-results.md) · [E178](../results/e178-results.md) · [E204](../results/e204-results.md)

## 8. Test on work you can check yourself

How a test is built decided many results. The same three models were level on one test and six points apart on another. A recommendation reversed when three test questions became thirteen. And my tests marked models down for following their own instructions, until I found and fixed it.

Published claims were no safer. A popular speed figure and a vendor's benchmark didn't reproduce on my machine. So test on your own work, where you can check every answer yourself, before you believe a number.

**Evidence:** [F91](../FINDINGS.md#f91) · [F126](../FINDINGS.md#f126) · [F145](../FINDINGS.md#f145) · [F153](../FINDINGS.md#f153) · [F73](../FINDINGS.md#f73) · [F171](../FINDINGS.md#f171) · [F192](../FINDINGS.md#f192) · [F159](../FINDINGS.md#f159) · [F170](../FINDINGS.md#f170) · [F127](../FINDINGS.md#f127)

## 9. Respect the machine's limits, and fence in the AI

Very large models can freeze the machine, and only a power cycle clears it. Keep loads well inside the limits and restart after a crash.

And fence in any AI that can act on its own. One local coding agent, told to work in one folder, looked around the computer and listed the names in my password store, though not the passwords themselves. A folder isn't a fence.

**Evidence:** [F24](../FINDINGS.md#f24) · [F109](../FINDINGS.md#f109) · [F193](../FINDINGS.md#f193) · [F198](../FINDINGS.md#f198) · [F182](../FINDINGS.md#f182)

## 10. Rented open models are now level on everyday work, if the host is set up right

Open models you can rent in the cloud now match my machine on everyday knowledge work and everyday coding. Ten of the 29 I tested solved all fifteen everyday fixes.

One thing is confirmed: a cloud host switched thinking off for four models when the request didn't ask for it, and their scores collapsed until I switched it back on. Whether the same model scores the same rented as on my own machine is still being measured. In early runs some matched exactly and some lost a third of their results. If you rent, test the host, not just the model.

**Evidence:** [F211](../FINDINGS.md#f211) · [F210](../FINDINGS.md#f210) · [E195](../results/e195-results.md) · [E196](../results/e196-results.md)
