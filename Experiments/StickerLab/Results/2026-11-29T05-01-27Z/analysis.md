# StickerLab comparison, November 29, 2026

The rerun produced **4 valid stickers out of 15 notes (26.7%)**, down from **9 out of 15 (60.0%)** in the previous live run. Median model time rose from **11.35 seconds to 14.48 seconds**. All four displayed stickers passed the text requirements and the repeat rules. Ten notes reached the word-limit rewrite and still had no valid sticker afterward. Apple’s model stopped the remaining note before either tool was called.

## Test setup

The current run used `xcrun swift run -c release stickerlab 1` from the StickerLab package on a Mac. It processed the same 15 scripted transcripts in the same order as the previous live run at 04:48:59 UTC, with a fresh display history and one note per simulated day. Both runs used ten styles, the requirements checker, and the same numeric caps for every text field, including Candy and both Chrome lines. The current catalog wording used 717 tokens versus 711 previously. The printed instructions and tool schemas used 499 tokens in both.

This is a repeatability comparison under the capped setup. The intermediate uncapped Candy and Chrome code was covered by unit tests. There’s no uncapped live batch in this comparison. The model generated one answer per note in each batch. A displayed style affects later eligibility, so the two runs can present different style subsets on the same later note. Timings measure model attempts and retries within the CLI. These are Mac timings.

The release run exited successfully. All eight Swift tests passed, including the regression test that sends an overlong draft to the checker and final validator for all ten styles and both Chrome fields. The [generated report](report.md) contains every transcript and retry, and the [raw results](results.json) contain exact timings and tool-call counts.

## Performance side by side

| Metric | Previous live run | Current run |
|---|---:|---:|
| Notes attempted | 15 | 15 |
| Valid and displayed | 9 (60.0%) | 4 (26.7%) |
| Returned with validation issues | 1 | 0 |
| No final pick | 5 | 11 |
| Guardrail stops before a tool call | 1 | 1 |
| Skipped because the eligible list was empty | 0 | 0 |
| Distinct styles among valid picks | 6 | 4 |
| Median total time per note | 11.35 s | 14.48 s |
| Median time for successful notes only | 11.98 s | 12.62 s |
| Median first pass, including tool fallbacks | 10.78 s | 13.93 s |
| 90th percentile total time, nearest rank | 14.51 s | 17.57 s |
| Longest total time | 15.88 s | 19.72 s |
| Sum of model time across the batch | 159.18 s | 206.73 s |
| Notes that called the catalog tool | 14 | 14 |
| Notes that called the catalog exactly once | 8 | 5 |
| Notes that used the inline-catalog fallback | 3 | 4 |
| Notes that called the requirements tool | 14 | 14 |
| Total requirements tool calls | 59 | 66 |
| Notes that continued without the checker after repeated calls | 9 | 12 |
| Word-limit rewrites | 7 | 10 |
| Word-limit rewrites that yielded a valid pick | 3 | 0 |
| Median time spent in the rewrite itself | 0.58 s | 0.61 s |
| Mean reported first-pass tokens for returned picks | 1,331 | 1,383 |
| Peak reported first-pass tokens for returned picks | 1,934 | 1,741 |

The valid-pick rate dropped **33.3 percentage points**, and the batch used **47.55 seconds** more model time. The median paired change was **+3.36 seconds**. Only two notes ran faster. Four notes passed both runs, five went from passing to failing, and six failed both. Every valid pick in the current run came through without a word-limit rewrite. The previous run had six valid picks before rewriting and gained three from rewrites.

Notes that hit the requirements-tool fallback had a median total time of **15.93 seconds** this time, up from **13.82 seconds** previously. Only **2 of those 12** yielded valid picks, compared with **5 of 9** previously. The two notes that used the checker and finished with it available both passed. The fallback is triggered by repeated checks, making this an observational comparison between different groups of attempts. The runner records checker calls and fallback use at the note level. Reported first-pass tokens come from the returned model response and can omit work in discarded turns and the separate rewrite.

## Per-note comparison

For a failed rewrite, the current column describes the rejected revised draft. The app-style names below refer to StickerLab’s catalog.

| Note | Previous outcome | Time | Current outcome | Time |
|---|---|---:|---|---:|
| Crying in the car | Pass · Die-Cut, “♥ forever” | 11.98 s | Chrome block exceeded both caps and the script line was empty | 16.89 s |
| Got the job | Pass · Candy, “got it” | 13.82 s | Die-Cut “I got it ♥” counted as four words under the lab’s whitespace rule | 17.57 s |
| Lunch with Sam | Label returned with an unexpected second field | 9.23 s | Text Messages rewrite returned 191 characters and 35 words | 17.24 s |
| Back at the gym | Pass · Text Messages, “first gym return” / “legs are jelly” | 9.12 s | Both Chrome lines exceeded their character and word caps | 16.33 s |
| Said no | Chrome script exceeded both caps | 10.47 s | Die-Cut “i said no ♥” counted as four words | 15.60 s |
| Quiet morning | Pass · Pixel, “woke” | 5.69 s | Pass · Candy, “woke” | 12.89 s |
| Rainy commute | Pass · Chrome, “bus” / “don’t know” | 14.51 s | Both Chrome lines exceeded their character and word caps | 13.52 s |
| Dog at the park | Die-Cut exceeded both caps | 14.09 s | Chrome script “woman looked” fit the two-word cap and exceeded the ten-character cap | 14.48 s |
| Coffee with dad | Die-Cut exceeded both caps | 11.35 s | Chrome block “new cafe” exceeded the seven-character, one-word caps | 13.31 s |
| Late pasta | Pass · Die-Cut, “pasta at ten” | 5.80 s | Pass · Chrome, “pasta” / “why not” | 6.54 s |
| Grandma’s recipe | Model flagged sensitive content | 0.45 s | Model flagged sensitive content | 0.54 s |
| Exam tomorrow | Pass · Candy, “it’s fine” | 10.15 s | Label “done what i can” fit the total caps and exceeded 12 characters on one line | 13.51 s |
| Sunset walk | Label rewrite left an empty line | 14.37 s | Arcade rewrite exceeded the character, word, and per-line caps | 16.26 s |
| New flat | Pass · Chrome, “home” / “us” | 15.88 s | Pass · Badge, “home now” | 12.35 s |
| Rambling day | Pass · Badge, “a good day” | 12.27 s | Pass · Text Messages, “work was fine” / “kind of boring” | 19.72 s |

## What failed

- **Chrome accounted for five of the ten failed rewrites.** Both Chrome fields have their own rules. The block allows up to seven characters and one word. The script allows up to ten characters and two words. The dog-park and dad-cafe notes illustrate why validating both fields matters. One rewrite hit the script character cap, and the other hit both block caps. Late pasta shows the format working with “pasta” / “why not.”
- **The rewrite sometimes fixed one rule and left another violation.** Lunch with Sam gained the required two-message separator but grew from 190 to 191 counted characters and stayed at 35 words. The Text Messages caps are 40 characters, ten words, and 20 characters per line. Exam nerves went from five words to four and still overflowed one line. Across revised fields there were ten total-character flags, ten word-count flags, three per-line character flags, and one missing-text flag. A draft can contribute several flags.
- **A standalone heart counts as a word in the current checker.** The two Die-Cut drafts “I got it ♥” and “i said no ♥” reached four whitespace-delimited tokens. Both fit the character cap. This is how the implemented check counts the heart, and it explains two of the failed outputs.
- **A valid sticker can still miss what makes the note memorable.** “Pasta” / “why not” preserves the late-night note’s casual tone, and “home now” captures the new-flat milestone. “Woke” is generic, and the rambling-day sticker focuses on work being boring while the description captures the reunion and other small wins. The description for the rejected dog-park draft also claimed the dog dragged the narrator. The transcript says the dog dragged a stick. The automated pass rate measures format and eligibility. These examples are a manual reading of the wording.

## Repeat rules and style variety

I independently reconstructed the eligible style list before each note from the accepted picks so far. All 15 lists and all four displayed picks matched both the rolling seven-day rule and the rule against a third consecutive display of the same style. The same check passed for the previous run. No tested attempt exhausted the eligible catalog.

The current run displayed Candy, Chrome, Badge, and Text Messages once each. The previous run displayed Candy, Chrome, and Die-Cut twice each and Badge, Pixel, and Text Messages once each. The current run had **8–10 eligible choices per note** with an average of **9.2**, compared with **6–10** and an average of **7.4** before. More rejections meant fewer styles entered display history, leaving more choices available later. The current run’s four valid results also gave it fewer opportunities to show a wider range of styles.

## Older experiment context

The November 27 daily batch produced 37 valid picks out of 45 and a 3.52-second median. It used an older 15-style catalog, word-only length checks, five notes per simulated day, a different repeat policy, and no dedicated requirements checker. These figures provide historical context. The 15-note November 29 comparison above is the closer benchmark for the current implementation. [November 27 run](../2026-11-27T16-57-42Z/report.md)
