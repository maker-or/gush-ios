# Inline catalog with a single Label text field

The single-field rerun produced **12 valid stickers out of 15**, compared with **3 of 15** using separate Label fields. Nine notes passed on the first session and the fail-safe recovered three more. Three notes finished without a valid sticker.

Both batches gave each of the same 15 notes all ten styles inline, used the same Swift limits, and allowed up to five fresh sessions with an early stop on guardrails. For this comparison I disabled structured Label fields in a temporary copy of the improved preset. That routes Label through the model’s single `text` field and the corresponding copy repair. Swift still validates optional `|` line breaks. The workspace’s default configuration was kept intact. The generated report calls this temporary preset `improved`.

| Metric | Separate Label fields | Single Label field |
|---|---:|---:|
| Passed | 3/15 | 12/15 |
| Failed copy validation | 11 | 1 |
| Stopped by model guardrail | 1 | 2 |
| Retry sessions | 47 | 10 |
| Median elapsed time per note | 8.50 s | 3.40 s |
| Total elapsed time across notes | 110.39 s | 59.46 s |

A retry is any session after the first. Per-note time covers initial generation and all retries.

| Scenario | Separate fields result | Time | Retries | Single field result | Time | Retries |
|---|---|---:|---:|---|---:|---:|
| Crying in the car | Copy failed | 9.28 s | 4 | Passed | 3.89 s | 0 |
| Got the job | Passed | 4.77 s | 1 | Passed | 4.51 s | 1 |
| Lunch with Sam | Copy failed | 8.82 s | 4 | Passed | 5.83 s | 2 |
| Back at the gym | Copy failed | 8.95 s | 4 | Passed | 3.43 s | 0 |
| Said no | Copy failed | 8.50 s | 4 | Passed | 3.05 s | 0 |
| Quiet morning | Copy failed | 8.97 s | 4 | Passed | 3.08 s | 0 |
| Rainy commute | Copy failed | 9.84 s | 4 | Copy failed | 8.69 s | 4 |
| Dog at the park | Copy failed | 9.31 s | 4 | Guardrail during repair | 5.77 s | 2 |
| Coffee with dad | Copy failed | 8.36 s | 4 | Passed | 4.61 s | 1 |
| Late pasta | Passed | 5.55 s | 2 | Passed | 3.21 s | 0 |
| Grandma’s recipe | Guardrail | 0.31 s | 0 | Guardrail | 0.29 s | 0 |
| Exam nerves | Copy failed | 7.99 s | 4 | Passed | 3.39 s | 0 |
| Sunset walk | Copy failed | 8.51 s | 4 | Passed | 3.21 s | 0 |
| New flat | Copy failed | 7.92 s | 4 | Passed | 3.09 s | 0 |
| Rambling day | Passed | 3.31 s | 0 | Passed | 3.40 s | 0 |

The rerun selected Candy seven times and Die-Cut seven times. Grandma’s recipe produced no draft. The separate-field batch selected Label 12 times, with one pass. The single-field configuration improved the end-to-end run and changed which styles the model chose. This comparison contains no selected Label drafts in the single-field batch, so it cannot measure Label’s pass rate when held fixed.

Rainy commute was the only rerun that reached the copy limit. Its last Die-Cut draft had 24 characters and four words, against caps of 14 characters and three words.

[Single-field generated report](report.md) · [Raw results](results.json) · [Separate-field report](../2026-11-29T07-03-35Z/report.md)
