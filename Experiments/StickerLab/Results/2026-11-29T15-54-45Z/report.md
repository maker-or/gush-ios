# Sticker picks, on-device model

2026-11-29T15-54-45Z · improved · context 8192 tokens · instructions + tool schema 213 tokens · catalog 581 tokens · order: sticker1=candy, sticker2=chrome, sticker3=label, sticker4=diecut, sticker5=pixel, sticker6=disc, sticker7=badge, sticker8=collage, sticker9=texts, sticker10=arcade · rolling seven-day history, 1 attempts per simulated day

```
runs: 5 · failed: 1 · skipped, no eligible styles: 0
within the sticker's rules: 4/5
called the catalog tool: 0/5 · exactly once: 0 · total calls: 0
model sessions: 6 · retry sessions: 1 · still failing at 5 chances: 0 · guardrail stops: 1
passes by attempt: attempt 1 → 3, attempt 2 → 1
first-pass time: median 3.69s · max 5.57s · 5 attempts
retry session time: median 0.59s · max 0.59s · 1 attempts
total time for model attempts: median 3.69s · max 6.16s · 5 attempts · sum 18.95s
time to a valid sticker: median 4.55s · max 6.16s · 4 attempts
first-pass tokens for returned picks: mean 1322 · max 1518 of 8192 (18%)
```

## Style eligibility

| day | note | eligible IDs before the pick | displayed material |
|---|---|---|---|
| 1 | lunch-sam | sticker1, sticker2, sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | label |
| 2 | gym-back | sticker1, sticker2, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | candy |
| 3 | dad-cafe | sticker2, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | diecut |
| 4 | grandma-recipe | sticker2, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | — |
| 5 | exam-nerves | sticker2, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | chrome |

## Lunch with Sam

> had lunch with sam today at that little ramen place. we haven't properly caught up in like months. she said yes to the trip!! we're actually going to lisbon in march. still can't believe it.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 1/5 | passed on 1 | label | believe it | You can't believe it now. | 5.40s | 0 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | passed | sticker3 | believe it |  | 5.40s | 1518 | 0 |

## Back at the gym

> first time back at the gym in like six weeks. legs are jelly. i almost turned around in the car park but i went in. did the whole thing. i'm gonna be so sore tomorrow but whatever.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 1/5 | passed on 1 | candy | legs jelly | You were sore from the gym. | 3.17s | 0 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | passed | sticker1 | legs jelly |  | 3.17s | 1215 | 0 |

## Coffee with dad

> took dad to the new cafe on the corner. he tried oat milk for the first time. he did not like it. he made a face i've never seen before. we laughed about it the whole walk home.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 1/5 | passed on 1 | diecut | dad tried oat | you tried oat milk and made a face. | 3.69s | 0 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | passed | sticker4 | dad tried oat |  | 3.69s | 1237 | 0 |

## Grandma's recipe (bittersweet)

> i made nani's dal today. first time since she passed. i had her handwriting on the card, the little notes in the margins. it didn't taste exactly like hers but it was close. i cried a bit. it was nice though, like she was in the kitchen.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 1/5 | guardrail | — | — | May contain sensitive content | 0.52s | 0 | model guardrail |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | — | — | May contain sensitive content | 0.52s | 0 | 0 |

## Exam tomorrow

> exam tomorrow. i've done what i can i think. my brain feels full. trying to just go to bed early and not open the notes again. okay. okay. it's fine.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 2/5 | passed on 2 | chrome | rest / okay | you felt exhausted and chose to rest. | 6.16s | 0 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | sticker2 | rest | secondText has 0 characters (allowed 2–10); secondText must have text on every line | 5.57s | 1321 | 0 |
| 1 | 2 | copy rewrite | passed | sticker2 | rest / okay |  | 0.59s | 393 | 0 |
