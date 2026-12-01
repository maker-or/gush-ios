# StickerLab rerun after copy-only checker feedback

**The catalog lookup improved, and the requirements checker loop persisted.** The model made exactly one catalog call on every scenario that reached it. It attempted five requirements calls on every scenario that reached the checker, for **70 calls across 14 notes**, up from **66** on the same number of notes. Valid stickers fell from **4/15 to 2/15**.

## What the rerun tested

I ran `xcrun swift run -c release stickerlab 1` on the Mac. Both batches processed the same 15 scripted notes in the same order, once each, with one note per simulated day and an empty history at the start. Each note got a fresh model session. Only a final sticker that passed the text and eligibility rules entered display history.

The current run combines three changes. The checker requires copy-only revisions on the first eligible sticker ID submitted. The model sees opaque IDs and visual descriptions in the catalog. The free-form `TextSlot.note` field is gone. I compared both catalog snapshots by internal style and verified that their character, word, line, and case limits match. The model-facing catalog went from 717 to 580 tokens. This was one live batch per version with the changes bundled, so the observed differences cannot be assigned to one edit.

## Results against the previous live run

| Metric | Previous | Current |
|---|---:|---:|
| Final stickers that passed the rules | 4/15 (26.7%) | 2/15 (13.3%) |
| Valid before the separate word-limit rewrite | 4 | 0 |
| Word-limit rewrites that recovered a valid sticker | 0/10 | 2/12 |
| Final failures of text rules | 10 | 11 |
| Model guardrail stops | 1 | 2 |
| Notes that called the catalog | 14/15 | 14/15 |
| Total catalog calls | 27 | 14 |
| Notes that called the catalog once | 5 | 14 |
| Catalog-tool fallbacks | 4 | 0 |
| Notes that called the requirements checker | 14/15 | 14/15 |
| Total requirements checker calls attempted | 66 | 70 |
| Notes that hit the checker’s fifth-call limit | 12 | 14 |
| Median time per note | 14.48 s | 15.89 s |
| 90th percentile time per note, nearest rank | 17.57 s | 33.71 s |
| Longest note | 19.72 s | 46.20 s |
| Total model time | 206.73 s | 285.41 s |

The fifth checker call counts as an attempted call. The tool returns feedback on up to four calls and throws on the fifth. All 14 notes with five calls took the existing fallback. The logs have call counts and final outcomes, so they establish that the loop persisted. The logs lack per-call verdicts, leaving open whether the model repeatedly submitted bad drafts or kept checking after a pass.

The total increased by 78.68 seconds. Eight individual notes got faster, even as the batch median rose. Grandma’s recipe took 33.71 seconds after reaching both tools, versus 0.54 seconds when it stopped before either tool in the previous batch. Sunset walk took 46.20 seconds versus 16.26 seconds. The logs measure both elapsed times and leave open why those model calls took longer.

## Per-note checker use and outcomes

| Note | Previous checker calls | Current checker calls | Current outcome | Current time |
|---|---:|---:|---|---:|
| Crying in the car | 5 | 5 | Candy rewrite still exceeded both caps | 16.17 s |
| Got the job | 5 | 5 | Label rewrite exceeded total and per-line caps | 16.93 s |
| Lunch with Sam | 5 | 5 | Label rewrite exceeded total and per-line caps | 15.89 s |
| Back at the gym | 5 | 5 | Label rewrite exceeded total and per-line caps | 15.58 s |
| Said no | 5 | 5 | Label rewrite exceeded the per-line character cap | 11.40 s |
| Quiet morning | 4 | 5 | Pass after rewrite · Candy “quiet morning” | 14.03 s |
| Rainy commute | 5 | 5 | Chrome script rewrite exceeded both caps | 18.75 s |
| Dog at the park | 5 | 5 | Pass after rewrite · Chrome “dog” / “so small” | 11.78 s |
| Coffee with dad | 5 | 5 | Label rewrite exceeded the per-line character cap | 12.14 s |
| Late pasta | 2 | 5 | Label rewrite exceeded total and per-line character caps | 15.07 s |
| Grandma’s recipe | 0 | 5 | Sensitive-content guardrail after tool calls | 33.71 s |
| Exam tomorrow | 5 | 0 | Unsafe-content guardrail before either tool | 1.82 s |
| Sunset walk | 5 | 5 | Label draft met the word cap and overflowed one line | 46.20 s |
| New flat | 5 | 5 | Candy rewrite exceeded the word cap | 25.78 s |
| Rambling day | 5 | 5 | Label rewrite exceeded the total character cap | 30.16 s |

Quiet morning passed both times. Dog at the park went from failing to passing. Late pasta, new flat, and rambling day went from passing to failing. The other ten missed a valid sticker in both runs. These are rule-compliance outcomes. The experiment does not assign an ideal style or score semantic fit.

## Where the failed picks came from

- **Long text still reached the rewrite.** Crying in the car entered the rewrite at 203 characters and 40 words. It was shortened to 31 characters and six words against Candy’s caps of 20 characters and three words.
- **Label accounted for eight of the eleven final text failures, with seven per-line violations.** Several rewrites fit the overall word and character caps and still put too much text on one line. Sunset walk is a separate gap in the current fallback. “walk pink sky unreal” fit the overall caps, so it never triggered the word-limit rewrite. It failed the 12-character per-line cap.
- **The two passes came from shortening the selected style’s copy.** Candy’s 143-character draft became “quiet morning.” Chrome kept the script “so small” and shortened its block copy from “tiny sausage dog found stick” to “dog.”
- **The repeat filter worked on the entire run.** I reconstructed all 15 eligible lists from accepted picks, confirmed they matched the seven-day and consecutive-display rules, and checked that both displayed stickers were eligible. No note exhausted the catalog.

The [generated report](report.md) includes all transcripts and rewrite text. The [raw results](results.json) contain exact timings and call counts. [Previous live report](../2026-11-29T05-01-27Z/report.md)
