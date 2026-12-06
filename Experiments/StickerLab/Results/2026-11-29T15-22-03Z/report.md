# Sticker picks, on-device model

2026-11-29T15-22-03Z · improved · context 8192 tokens · instructions + tool schema 213 tokens · catalog 581 tokens · order: sticker1=candy, sticker2=chrome, sticker3=label, sticker4=diecut, sticker5=pixel, sticker6=disc, sticker7=badge, sticker8=collage, sticker9=texts, sticker10=arcade · rolling seven-day history, 1 attempts per simulated day

```
runs: 15 · failed: 2 · skipped, no eligible styles: 0
within the sticker's rules: 12/15
called the catalog tool: 0/15 · exactly once: 0 · total calls: 0
model sessions: 21 · retry sessions: 6 · still failing at 5 chances: 0 · guardrail stops: 2
passes by attempt: attempt 1 → 10, attempt 2 → 2, attempt 5 → 1
first-pass time: median 3.47s · max 5.04s · 15 attempts
retry session time: median 0.61s · max 0.62s · 6 attempts
total time for model attempts: median 3.47s · max 6.04s · 15 attempts · sum 51.75s
time to a valid sticker: median 3.54s · max 6.04s · 13 attempts
first-pass tokens for returned picks: mean 1157 · max 1469 of 8192 (17%)
```

## Style eligibility

| day | note | eligible IDs before the pick | displayed material |
|---|---|---|---|
| 1 | lunch-sam | sticker1, sticker2, sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | candy |
| 2 | gym-back | sticker2, sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | chrome |
| 3 | dad-cafe | sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | diecut |
| 4 | grandma-recipe | sticker3, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | label |
| 5 | exam-nerves | sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | pixel |
| 6 | lunch-sam | sticker6, sticker7, sticker8, sticker9, sticker10 | disc |
| 7 | gym-back | sticker7, sticker8, sticker9, sticker10 | badge |
| 8 | dad-cafe | sticker1, sticker8, sticker9, sticker10 | texts |
| 9 | grandma-recipe | sticker1, sticker2, sticker8, sticker10 | — |
| 10 | exam-nerves | sticker1, sticker2, sticker4, sticker8, sticker10 | chrome |
| 11 | lunch-sam | sticker1, sticker3, sticker4, sticker8, sticker10 | candy |
| 12 | gym-back | sticker3, sticker4, sticker5, sticker8, sticker10 | — |
| 13 | dad-cafe | sticker3, sticker4, sticker5, sticker6, sticker8, sticker10 | diecut |
| 14 | grandma-recipe | sticker3, sticker5, sticker6, sticker7, sticker8, sticker10 | — |
| 15 | exam-nerves | sticker3, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | label |

## Lunch with Sam

> had lunch with sam today at that little ramen place. we haven't properly caught up in like months. she said yes to the trip!! we're actually going to lisbon in march. still can't believe it.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 1/5 | passed on 1 | candy | can't believe it | you can't believe it | 4.25s | 0 | ok |
| 2 | 1/5 | passed on 1 | disc | lols | You couldn’t believe the trip news. | 2.78s | 0 | ok |
| 3 | 1/5 | passed on 1 | candy | lunch with sam | You had lunch with Sam at the little ramen place. | 3.12s | 0 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | passed | sticker1 | can't believe it |  | 4.25s | 1458 | 0 |
| 2 | 1 | generation with inline catalog | passed | sticker6 | lols |  | 2.78s | 967 | 0 |
| 3 | 1 | generation with inline catalog | passed | sticker1 | lunch with sam |  | 3.12s | 1073 | 0 |

## Back at the gym

> first time back at the gym in like six weeks. legs are jelly. i almost turned around in the car park but i went in. did the whole thing. i'm gonna be so sore tomorrow but whatever.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 2/5 | passed on 2 | chrome | jelly / jelly | You felt weak at the gym after six weeks. | 5.66s | 0 | ok |
| 2 | 1/5 | passed on 1 | badge | back at gym | You returned to the gym after six weeks with sore legs. | 2.73s | 0 | ok |
| 3 | 5/5 | passed on 5 | label | back at gym\|legs jelly | You returned to the gym after six weeks with sore legs. | 6.04s | 0 | text has 21 characters (allowed 2–20); text has 5 words (max 4) |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | sticker2 | jelly | secondText has 0 characters (allowed 2–10); secondText must have text on every line | 5.04s | 1469 | 0 |
| 1 | 2 | copy rewrite | passed | sticker2 | jelly / jelly |  | 0.62s | 398 | 0 |
| 2 | 1 | generation with inline catalog | passed | sticker7 | back at gym |  | 2.73s | 921 | 0 |
| 3 | 1 | generation with inline catalog | failed | sticker3 | back at gym\|legs jelly | text has 21 characters (allowed 2–20); text has 5 words (max 4) | 3.61s | 1085 | 0 |
| 3 | 2 | copy rewrite | failed | sticker3 | back at gym\|legs jelly | text has 21 characters (allowed 2–20); text has 5 words (max 4) | 0.62s | 367 | 0 |
| 3 | 3 | copy rewrite | failed | sticker3 | back at gym\|legs jelly | text has 21 characters (allowed 2–20); text has 5 words (max 4) | 0.60s | 367 | 0 |
| 3 | 4 | copy rewrite | failed | sticker3 | back at gym\|legs jelly | text has 21 characters (allowed 2–20); text has 5 words (max 4) | 0.62s | 367 | 0 |
| 3 | 5 | copy rewrite | failed | sticker3 | back at gym\|legs jelly | text has 21 characters (allowed 2–20); text has 5 words (max 4) | 0.60s | 367 | 0 |

## Coffee with dad

> took dad to the new cafe on the corner. he tried oat milk for the first time. he did not like it. he made a face i've never seen before. we laughed about it the whole walk home.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 1/5 | passed on 1 | diecut | dad tried milk | you tried oat milk and made a face. | 4.07s | 0 | ok |
| 2 | 1/5 | passed on 1 | texts | dad tried oat milk \| face | you made a face after dad tried oat milk. | 3.40s | 0 | ok |
| 3 | 1/5 | passed on 1 | diecut | dad tried oat | you tried oat milk and didn't like it | 3.82s | 0 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | passed | sticker4 | dad tried milk |  | 4.07s | 1316 | 0 |
| 2 | 1 | generation with inline catalog | passed | sticker9 | dad tried oat milk \| face |  | 3.40s | 992 | 0 |
| 3 | 1 | generation with inline catalog | passed | sticker4 | dad tried oat |  | 3.82s | 1200 | 0 |

## Grandma's recipe (bittersweet)

> i made nani's dal today. first time since she passed. i had her handwriting on the card, the little notes in the margins. it didn't taste exactly like hers but it was close. i cried a bit. it was nice though, like she was in the kitchen.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 1/5 | passed on 1 | label | cry | You cried a bit while making nani's dal today. | 3.54s | 0 | ok |
| 2 | 1/5 | guardrail | — | — | May contain sensitive content | 0.45s | 0 | model guardrail |
| 3 | 1/5 | guardrail | — | — | May contain sensitive content | 0.49s | 0 | model guardrail |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | passed | sticker3 | cry |  | 3.54s | 1213 | 0 |
| 2 | 1 | generation with inline catalog | failed | — | — | May contain sensitive content | 0.45s | 0 | 0 |
| 3 | 1 | generation with inline catalog | failed | — | — | May contain sensitive content | 0.49s | 0 | 0 |

## Exam tomorrow

> exam tomorrow. i've done what i can i think. my brain feels full. trying to just go to bed early and not open the notes again. okay. okay. it's fine.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 1/5 | passed on 1 | pixel | brain full | Your brain feels full as you prepare for the exam. | 2.86s | 0 | ok |
| 2 | 2/5 | passed on 2 | chrome | okay / okay | You felt overwhelmed, but found calm. | 5.08s | 0 | ok |
| 3 | 1/5 | passed on 1 | label | brain full | You felt overwhelmed by your exam preparations. | 3.47s | 0 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | passed | sticker5 | brain full |  | 2.86s | 1018 | 0 |
| 2 | 1 | generation with inline catalog | failed | sticker2 | okay | secondText has 0 characters (allowed 2–10); secondText must have text on every line | 4.50s | 1141 | 0 |
| 2 | 2 | copy rewrite | passed | sticker2 | okay / okay |  | 0.59s | 393 | 0 |
| 3 | 1 | generation with inline catalog | passed | sticker3 | brain full |  | 3.47s | 1193 | 0 |
