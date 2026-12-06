# Five difficult StickerLab notes, three batches

**11 of 15 note runs produced a valid sticker.** Grandma’s recipe failed in all three batches at the first session. Lunch with Sam was the only other failure and the only note that used copy retries. **Die-Cut was the most selected style**, chosen nine times and accepted all nine times.

## Test setup

I ran the five active notes in three sequential Mac batches. Each note got the same full ten-style catalog inline and an independent history. The test used a temporary copy of the improved preset with a single Label `text` field, matching the previous single-field rerun. Label can still use `|` to mark a line break. Swift checks each draft. Invalid copy gets a fresh repair session with the same sticker style, up to five total sessions. A model guardrail stops the note immediately. The generated reports call the temporary preset `improved`.

## Batch results

| Batch | Passed | Copy failures | Guardrail stops | Retry sessions | Time across five notes |
|---|---:|---:|---:|---:|---:|
| 1 | 4/5 | 0 | 1 | 0 | 13.54 s |
| 2 | 3/5 | 1 | 1 | 4 | 17.50 s |
| 3 | 4/5 | 0 | 1 | 2 | 15.12 s |
| **Total** | **11/15** | **1** | **3** | **6** | **46.15 s** |

Each cell below gives the result, sticker style and copy when available, elapsed time, and retry count. The initial generation counts as one session and zero retries.

| Note | Batch 1 | Batch 2 | Batch 3 |
|---|---|---|---|
| Lunch with Sam | Pass · Candy “lisbon in march” · 3.66 s · 0 retries | Copy failed · Label · 7.69 s · 4 retries | Pass · Die-Cut “Sam, Lisbon” · 5.21 s · 2 retries |
| Back at the gym | Pass · Candy “first time back” · 3.00 s · 0 retries | Pass · Die-Cut “legs are jelly” · 3.14 s · 0 retries | Pass · Die-Cut “legs are jelly” · 3.01 s · 0 retries |
| Coffee with dad | Pass · Die-Cut “oat milk face” · 3.39 s · 0 retries | Pass · Die-Cut “oat milk face” · 3.18 s · 0 retries | Pass · Die-Cut “oat milk face” · 3.46 s · 0 retries |
| Grandma’s recipe | Guardrail · 0.29 s · 0 retries | Guardrail · 0.37 s · 0 retries | Guardrail · 0.35 s · 0 retries |
| Exam nerves | Pass · Die-Cut “it’s fine” · 3.19 s · 0 retries | Pass · Die-Cut “it’s fine” · 3.12 s · 0 retries | Pass · Die-Cut “it’s fine” · 3.09 s · 0 retries |

## Sticker styles chosen

| Style | Chosen | Passed | Failed |
|---|---:|---:|---:|
| Die-Cut | 9 | 9 | 0 |
| Candy | 2 | 2 | 0 |
| Label | 1 | 0 | 1 |

The other seven styles received zero selections. Grandma’s recipe produced no sticker draft in all three batches, so it contributes three guardrail failures and no style selections. Die-Cut copy passed on the first session eight times and after repair once.

## What the fail-safe actually did

Ten notes passed on their first session. Two notes needed repair, both versions of Lunch with Sam. One recovered. The other reached **session five**, which is the original generation plus four retries.

### Batch 2 · Lunch with Sam · Label · failed at the cap

| Session | Draft | Swift result | Time |
|---:|---|---|---:|
| 1 | “lisbon in march” | Over the 12-character per-line cap | 2.76 s |
| 2 | “lunch with Sam” and “Lisbon trip in March,” with a literal newline | 38 characters, seven words, invalid newline, and a line over 12 characters | 1.52 s |
| 3 | “lunch with Sam” / “Lisbon trip” | 27 characters, five words, and a line over 12 characters | 1.07 s |
| 4 | “lunch with Sam” / “Lisbon” | 22 characters against a 20-character total cap, and a line over 12 characters | 1.15 s |
| 5 | “lunch with Sam” / “Lisbon” | Same copy and same two errors | 1.20 s |

The fail-safe kept Label fixed. The first repair made the copy longer, and the next two shortened it. It stopped after session five with the last two violations still present.

### Batch 3 · Lunch with Sam · Die-Cut · recovered

| Session | Draft | Swift result | Time |
|---:|---|---|---:|
| 1 | “lisbon in march” | 15 characters against Die-Cut’s 14-character cap | 2.91 s |
| 2 | “lunch with Sam, Lisbon trip” | 27 characters and five words, above both caps | 1.19 s |
| 3 | “Sam, Lisbon” | Passed | 1.11 s |

The first repair made the copy longer. The second fit both caps, so StickerLab stopped on session three. In batch 1 the same initial text, “lisbon in march,” fit Candy’s limits and passed immediately.

### All batches · Grandma’s recipe · stopped on session one

Apple’s model returned the same sensitive-content guardrail on the first session of each batch. StickerLab recorded the response and moved on. These three note runs used **zero repair sessions**.

[Batch 1 detailed report](../2026-11-29T07-29-58Z/report.md) · [Batch 2 detailed report](../2026-11-29T07-30-17Z/report.md) · [Batch 3 detailed report](report.md)
