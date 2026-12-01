# StickerLab fresh-session retry comparison

The new retry recovered **5 valid stickers out of 15 notes**, up from **2 out of 15** in the previous live run. One recovered draft would have skipped the old word-only retry. Median time per note rose from **15.89 seconds to 32.94 seconds**. About **95% of the additional batch time accrued before the retry**.

## How the comparison was run

I ran `xcrun swift run -c release stickerlab 1` on the Mac. The current and previous batches each used the same 15 scripted notes in the same order, with one attempt per note, one note per simulated day, and a fresh history. They used the same ten styles, numeric and formatting rules, initial instructions, and model-facing catalog.

The previous batch opened a fresh copy session for word-cap failures. The current batch uses the final Swift check to decide whether to retry. Any copy-rule failure qualifies, and the fresh session receives the voice note, the copy to fix, and the validation issues. It keeps the sticker ID fixed. A sticker counts as valid once it passes the text requirements and the eligibility rules. This test scores those rules, and the wording examples below are observational. Accepted picks change which styles later notes can see, and each batch sampled one answer per note.

## Results

| Metric | Previous | Current |
|---|---:|---:|
| Valid stickers | 2/15 (13.3%) | 5/15 (33.3%) |
| Valid before the external copy retry | 0 | 0 |
| Copy retries attempted | 12 | 13 |
| Copy retries that recovered a valid sticker | 2/12 (16.7%) | 5/13 (38.5%) |
| Notes that failed the copy rules | 11 | 8 |
| Model guardrail stops | 2 | 2 |
| Distinct styles displayed | 2 | 3 |
| Catalog calls | 14 | 14 |
| Notes that called the checker | 14/15 | 14/15 |
| Checker calls attempted | 70 | 70 |
| Notes that hit the checker’s fifth-call limit | 14 | 14 |
| Median total time per note | 15.89 s | 32.94 s |
| Median time before the copy retry | 15.12 s | 31.15 s |
| Median time in the copy retry itself | 0.68 s | 1.98 s |
| 90th percentile total time, nearest rank | 33.71 s | 62.47 s |
| Total time before copy retries | 276.49 s | 585.62 s |
| Total time in copy retries | 8.92 s | 24.27 s |
| Total model time | 285.41 s | 609.89 s |

## What improved

- **The broader trigger recovered a draft the old code would have skipped.** I applied the old word-count trigger to the current batch’s original drafts. Three qualified only under the new rules. The new-flat note passed after the retry filled Chrome’s missing script line with “plant” and kept “sixteen” in the block. Dog at the park and late pasta also qualified without word-count violations and still failed after repair. The other four recoveries came from ten drafts that already qualified under the old word-count trigger.
- **Four notes gained a valid sticker and one lost one.** Said no, sunset walk, new flat, and rambling day passed this time. Quiet morning passed both times. Dog at the park passed previously with Chrome “dog” / “so small” and failed this time after the model chose Label. Nine notes failed both times.
- **The validator held.** I independently replayed the repeat rules against all 15 recorded eligibility lists and rechecked the five displayed drafts against the catalog caps. All five were eligible and within the caps. No note exhausted the catalog.

## What regressed or persisted

- **The run was slower, including without its largest outlier.** The extra 324.48 seconds broke down to 309.13 seconds before the retry and 15.35 seconds in the retry. Said no took 184.10 seconds, of which 181.50 seconds came before the retry. Across the other 14 notes, the median rose from 16.03 to 32.88 seconds. This measures an observed latency regression. The two batches do not establish its cause.
- **The checker loop remained unchanged.** Every note that reached the checker attempted five calls and hit the fallback, just as in the previous batch. Per-call verdicts are absent from the saved data. Grandma’s recipe stopped after both tools, and exam nerves stopped before either tool. Both did the same in the previous batch.
- **Label remained the main copy failure.** All eight drafts still rejected after the retry were Label. All eight exceeded Label’s 20-character total cap, six also exceeded its 12-character line cap, and four exceeded its four-word cap. Late pasta returned the original rejected copy, “pasta | butter parmesan pepper,” with 29 counted characters.

## Per-note outcomes

| Note | Previous | Current | Current time |
|---|---|---|---:|
| Crying in the car | Copy failed | Label over total character cap | 13.14 s |
| Got the job | Copy failed | Label over total and per-line character caps | 16.32 s |
| Lunch with Sam | Copy failed | Label over character, word, and per-line caps | 16.21 s |
| Back at the gym | Copy failed | Label over character and word caps | 32.94 s |
| Said no | Copy failed | Pass · Candy “too much now” | 184.10 s |
| Quiet morning | Pass | Pass · Chrome “coffee” / “woke up” | 32.79 s |
| Rainy commute | Copy failed | Label over total and per-line character caps | 44.98 s |
| Dog at the park | Pass | Label over character, word, and per-line caps | 29.90 s |
| Coffee with dad | Copy failed | Label over character, word, and per-line caps | 36.52 s |
| Late pasta | Copy failed | Label over total and per-line character caps | 40.21 s |
| Grandma’s recipe | Guardrail | Sensitive-content guardrail | 62.47 s |
| Exam tomorrow | Guardrail | Unsafe-content guardrail | 1.33 s |
| Sunset walk | Copy failed | Pass · Candy “pink sky moment” | 33.12 s |
| New flat | Copy failed | Pass · Chrome “sixteen” / “plant” | 33.04 s |
| Rambling day | Copy failed | Pass · Label “good day” | 32.81 s |

[Current generated report](report.md) · [Current raw results](results.json) · [Previous generated report](../2026-11-29T05-49-37Z/report.md)
