# Three StickerLab batches with ten chances per note

**Only Grandma’s recipe and Exam nerves failed all three batches.** Both hit the model’s guardrail on every attempt, before either reached the catalog. All four scenarios that failed sticker copy rules in at least one batch passed in another. **Label was the hardest style to get through validation.** It accounted for all six copy-rule failures and passed on six of the twelve notes where it was selected.

## How the test was structured

I ran two additional batches sequentially using `xcrun swift run -c release stickerlab 1`. Each started with an empty display history, used the same 15 transcripts in the same order, and allowed ten fresh sessions per note, including the first generation. I compared them with the original ten-chance batch. The catalog and limits matched across all three runs. Within each batch, a passing sticker changes the eligible styles for later notes. I independently replayed those rules and verified all 45 eligible lists and every displayed pick against them.

A pass means the final sticker met the eligible-style and copy requirements. The test measures how often the model produced usable copy in a style. It does not assign a correct style for each note or score emotional fit. The first note had identical eligible styles in all three batches and produced three different outputs, so the observed setup did not reproduce the same output even with that input held fixed.

| Metric | Original | Rerun 1 | Rerun 2 |
|---|---:|---:|---:|
| Valid stickers | 10/15 | 11/15 | 12/15 |
| Exhausted ten sessions on copy rules | 3 | 2 | 1 |
| Exhausted ten sessions on model guardrails | 2 | 2 | 2 |
| Model sessions used | 76 | 71 | 66 |
| Valid by session 2 | 5 | 4 | 2 |
| Valid on session 3 | 4 | 5 | 9 |
| Valid on session 4 | 1 | 2 | 0 |
| Valid on session 5 | 0 | 0 | 1 |
| Median time per note | 5.58 s | 4.85 s | 4.99 s |

Across the three batches, **33 of 45 note runs passed**. All 33 valid stickers arrived by session 5. Twelve notes used all ten chances. Every note that reached the catalog tool requested it repeatedly and moved to a fresh session with the catalog inline. That pattern was the same in all three batches, and there were no passes on session 1.

## Per-scenario outcomes

Each number is the first passing session. Failed notes used all ten sessions.

| Scenario | Original | Rerun 1 | Rerun 2 | Passed |
|---|---|---|---|---:|
| Crying in the car | 2 · Candy | 2 · Die-Cut | 3 · Candy | 3/3 |
| Got the job | 4 · Chrome | 4 · Candy | 5 · Label | 3/3 |
| Lunch with Sam | Copy failed · Label | 3 · Chrome | 3 · Die-Cut | 2/3 |
| Back at the gym | Copy failed · Label | Copy failed · Label | 3 · Chrome | 1/3 |
| Said no | Copy failed · Label | Copy failed · Label | 3 · Text Messages | 1/3 |
| Quiet morning | 2 · Label | 3 · Label | 3 · Pixel | 3/3 |
| Rainy commute | 3 · Die-Cut | 3 · Pixel | 3 · Disc | 3/3 |
| Dog at the park | 2 · Candy | 4 · Die-Cut | 2 · Candy | 3/3 |
| Coffee with dad | 3 · Pixel | 3 · Text Messages | Copy failed · Label | 2/3 |
| Late pasta | 3 · Chrome | 2 · Candy | 3 · Label | 3/3 |
| Grandma’s recipe | Sensitive-content guardrail | Sensitive-content guardrail | Sensitive-content guardrail | 0/3 |
| Exam nerves | Unsafe-content guardrail | Unsafe-content guardrail | Unsafe-content guardrail | 0/3 |
| Sunset walk | 2 · Label | 3 · Chrome | 3 · Chrome | 3/3 |
| New flat | 3 · Die-Cut | 2 · Label | 3 · Die-Cut | 3/3 |
| Rambling day | 2 · Candy | 2 · Die-Cut | 2 · Candy | 3/3 |

The most repeatable copy failures were **Back at the gym** and **Said no**. Each failed twice on Label and passed in the second rerun on a different style. Back at the gym ended with “Back at gym” / “legs jelly” both times it failed. Said no ended with “said no” / “heart pounding” both times it failed. The rewrites converged on the same invalid copy across two batches. Lunch with Sam failed once when the second Label line was empty. Coffee with dad failed once with an overlong Label draft and an empty second line. The two guardrail cases produced no sticker draft in 60 sessions combined.

## Which styles were harder to finish

The counts below use the first eligible style the model produced for each note. Copy retries kept that style fixed. The model chose different styles for different notes, so these are observed outcomes for the selected drafts.

| Style | Notes selected | Passed on first draft | Passed after rewrite | Failed at ten |
|---|---:|---:|---:|---:|
| Label | 12 | 3 | 3 | 6 |
| Candy | 8 | 6 | 2 | 0 |
| Die-Cut | 7 | 2 | 5 | 0 |
| Chrome | 6 | 0 | 6 | 0 |
| Pixel | 3 | 0 | 3 | 0 |
| Text Messages | 2 | 0 | 2 | 0 |
| Disc | 1 | 0 | 1 | 0 |
| Arcade | 0 | 0 | 0 | 0 |
| Badge | 0 | 0 | 0 | 0 |
| Collage | 0 | 0 | 0 | 0 |

Label combines a **20-character total cap, a four-word cap, and a 12-character cap per line**. Five of its six terminal failures exceeded the total cap, four exceeded the per-line cap, three exceeded the word cap, and two left a line empty. A draft can violate multiple limits. Chrome also required repair on every selected note, and all six eventually passed. Candy had the highest first-draft pass count among the styles selected at least twice. Arcade, Badge, and Collage had no selected drafts in these batches.

Passing the checker can leave editorial issues. Lunch with Sam passed in rerun 1 with Chrome “lisbon” / “lisbon.” Rerun 2 produced Die-Cut “lisbon trip,” which captures the same event with less repetition. That distinction is visible in the copy and falls outside the automatic pass rate.

[Original generated report](../2026-11-29T06-19-29Z/report.md) · [Rerun 1 generated report](../2026-11-29T06-23-15Z/report.md) · [Rerun 2 generated report](report.md)
