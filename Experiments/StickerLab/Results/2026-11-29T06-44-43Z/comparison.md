# StickerLab comparison with fixed eligibility

**Putting the catalog inline was the clearest improvement.** The inline-only batch produced **13/15 valid stickers**, versus **12/15** in the baseline, and cut median time to a valid sticker from **5.15 seconds to 1.90 seconds**. The final version with all changes produced **10/15 valid stickers** in **2.14 seconds** median per successful note. I rated seven stickers as specific, grounded, and readable in each of those three batches.

## Method

I replayed the same 15 notes in order on the Mac with Apple’s on-device model. Each comparison preset received the **same ordered eligible style IDs for each note**, copied from the [reference run](../2026-11-29T06-24-35Z/results.json). I checked all 75 recorded lists against that fixture. Freezing the lists prevents one version’s earlier choices from changing what later notes can select. Normal StickerLab runs still use live repeat history.

The first three presets add one change at a time. The fourth adds field-specific copy repair, a five-session budget, and immediate guardrail termination. The fifth retains those changes and adds the original note back to the repair prompt for grounding after the editorial review exposed unsupported copy. All presets use fresh sessions and the same text limits. This is one live batch per preset, with a single manual editorial review. The presets can shift which style the model chooses, so comparisons within styles have small and unequal samples.

```sh
xcrun swift run -c release stickerlab 1 --variant=improved --eligible-from=Results/2026-11-29T06-24-35Z/results.json
```

The supported presets are `baseline`, `inline`, `structured-label`, and `improved`. The current default is `improved`, with the grounded repair prompt. The earlier copy-only repair run is retained below as an intermediate measurement.

## Mechanical results

| Preset | Valid | Sessions | Median sessions to a pass | Median time to a valid sticker | Total model time | Catalog calls |
|---|---:|---:|---:|---:|---:|---:|
| Baseline · catalog tool | 12/15 | 69 | 3 | 5.15 s | 76.35 s | 39 |
| Inline catalog only | 13/15 | 40 | 1 | 1.90 s | 35.71 s | 0 |
| Inline + structured Label | 10/15 | 70 | 2 | 2.32 s | 60.51 s | 0 |
| All changes · initial copy-only prompt | 14/15 | 28 | 2 | 2.18 s | 34.01 s | 0 |
| All changes · final grounded prompt | 10/15 | 37 | 1.5 | 2.14 s | 43.41 s | 0 |

The baseline hit the catalog fallback on all 13 notes that reached the tool. Inline-only removed that extra session and produced seven valid stickers on the first session. Its median time to a valid sticker was 63% lower than the baseline. Median elapsed time across all 15 notes also dropped, from 4.75 to 1.90 seconds. Comparing only the 12 notes that passed in both presets, the median paired gain was 2.88 seconds per note.

Structured Label uses `line1` and an optional `line2`. Swift trims the field edges, assembles the lines, and applies the existing 12-character per-line, 20-character total, and four-word limits. The schema change by itself drew four Label selections and all four failed. Inline-only drew two Label selections and one passed. The initial focused-repair run recovered all four of its Label selections. The grounded repair run passed one of four, with three Label failures and one additional Die-Cut failure. Separate fields give Swift explicit layout, and the model still needs to write short enough copy.

The five-session budget was sufficient for every successful pick observed, including across the ten-session presets. None of the 59 successes in the five batches arrived after session five. The final preset accepted five notes on session one, four on session two, and one on session three. Four other notes used its full five-session copy budget. Grandma’s recipe stopped after one guardrail response in both five-session runs, compared with ten in each earlier run. Exam nerves hit a guardrail in the baseline and passed in all four inline runs. Those are observed outcomes of these sessions.

## Editorial review

I rated each mechanically valid sticker against three criteria.

- **S, specificity.** The copy identifies a detail or action that helps recall this note.
- **G, grounding and tone.** It fits what the narrator said and how the moment felt.
- **R, readability.** It reads naturally as short sticker copy, including across lines.

Each criterion is binary. A sticker is counted as editorial-ready when it gets all three. Failed drafts are excluded from criterion scores and still counted in the full-corpus denominator.

| Preset | Specific | Grounded | Readable | All three among valid | All three across notes |
|---|---:|---:|---:|---:|---:|
| Baseline | 8/12 | 11/12 | 9/12 | 7/12 | 7/15 |
| Inline catalog only | 7/13 | 13/13 | 12/13 | 7/13 | 7/15 |
| Inline + structured Label | 6/10 | 10/10 | 10/10 | 6/10 | 6/15 |
| All changes · initial copy-only prompt | 4/14 | 12/14 | 10/14 | 3/14 | 3/15 |
| All changes · final grounded prompt | 7/10 | 10/10 | 10/10 | 7/10 | 7/15 |

The initial copy-only repair passed the numeric rules with “bob” / “near” for the gym note, even though the note mentioned no Bob. It also turned Lunch with Sam into “LIS” and the new-flat note into “fresh breeze.” Adding the original note to the focused repair prompt coincided with more grounded copy for these cases. The final run returned “gym” / “car park,” “lunch with sam,” and “sixteen days.” It still produced generic accepted phrases such as “PERFECT” and “good day.” The restored context improved this review score relative to the initial focused prompt and reduced the number of mechanically valid stickers in the same comparison.

## Per-note comparison

Cells show the passing session and the editorial score in S/G/R order. “Fail” means no valid copy at the preset’s limit. “Guardrail” means a model response ended without a valid draft.

| Note | Baseline | Inline only | Structured Label | Initial focused | Final grounded |
|---|---|---|---|---|---|
| Crying in the car | 3 · 011 | 1 · 011 | Fail | 4 · 111 | Fail |
| Got the job | 4 · 000 | 3 · 010 | Fail | 3 · 111 | Fail |
| Lunch with Sam | 4 · 111 | 2 · 111 | 3 · 111 | 2 · 010 | 3 · 111 |
| Back at the gym | 3 · 010 | 2 · 011 | 2 · 011 | 2 · 000 | 2 · 111 |
| Said no | 5 · 111 | 2 · 111 | 2 · 111 | 2 · 011 | 2 · 111 |
| Quiet morning | 3 · 111 | 1 · 111 | 1 · 011 | 1 · 011 | 1 · 111 |
| Rainy commute | 3 · 111 | 1 · 111 | 2 · 111 | 2 · 011 | 2 · 111 |
| Dog at the park | 2 · 110 | 1 · 111 | 1 · 111 | 1 · 111 | 1 · 111 |
| Coffee with dad | Fail | Fail | Fail | 3 · 110 | Fail |
| Late pasta | 4 · 111 | 1 · 011 | Fail | 1 · 011 | 1 · 011 |
| Grandma’s recipe | Guardrail | Guardrail | Guardrail | Guardrail | Guardrail |
| Exam nerves | Guardrail | 1 · 011 | 3 · 011 | 1 · 011 | 1 · 011 |
| Sunset walk | 3 · 111 | 2 · 111 | 3 · 111 | 2 · 010 | Fail |
| New flat | 3 · 111 | 2 · 111 | 2 · 111 | 2 · 001 | 2 · 111 |
| Rambling day | 2 · 011 | 1 · 011 | 1 · 011 | 1 · 011 | 1 · 011 |

All 16 Swift tests passed, including tests for structured Label assembly, retaining valid copy, the five-session cap, and stopping on a guardrail. The clearest result to carry forward from this sample is the inline catalog. The structured fields and focused prompt remain available for testing, with weaker evidence that they improve end-to-end yield.

[Baseline](../2026-11-29T06-40-39Z/report.md) · [Inline only](../2026-11-29T06-41-16Z/report.md) · [Structured Label](../2026-11-29T06-42-18Z/report.md) · [Initial focused repair](../2026-11-29T06-42-53Z/report.md) · [Final grounded repair](report.md)
