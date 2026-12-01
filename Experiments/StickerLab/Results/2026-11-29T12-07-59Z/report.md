# Sticker picks, on-device model

2026-11-29T12-07-59Z · improved · context 8192 tokens · instructions + tool schema 125 tokens · catalog 581 tokens · order: sticker1=candy, sticker2=chrome, sticker3=label, sticker4=diecut, sticker5=pixel, sticker6=disc, sticker7=badge, sticker8=collage, sticker9=texts, sticker10=arcade · rolling seven-day history, 1 attempts per simulated day

```
runs: 15 · failed: 15 · skipped, no eligible styles: 0
within the sticker's rules: 0/15
called the catalog tool: 0/15 · exactly once: 0 · total calls: 0
model sessions: 63 · retry sessions: 48 · still failing at 5 chances: 12 · guardrail stops: 3
passes by attempt: none
first-pass time: median 2.07s · max 2.78s · 15 attempts
retry session time: median 0.74s · max 0.82s · 48 attempts
total time for model attempts: median 5.01s · max 5.59s · 15 attempts · sum 62.29s
time to a valid sticker: — (0 attempts)
first-pass tokens for returned picks: mean 0 · max 0 of 8192 (0%)
```

## Style eligibility

| day | note | eligible IDs before the pick | displayed material |
|---|---|---|---|
| 1 | lunch-sam | sticker1, sticker2, sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | — |
| 2 | gym-back | sticker1, sticker2, sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | — |
| 3 | dad-cafe | sticker1, sticker2, sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | — |
| 4 | grandma-recipe | sticker1, sticker2, sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | — |
| 5 | exam-nerves | sticker1, sticker2, sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | — |
| 6 | lunch-sam | sticker1, sticker2, sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | — |
| 7 | gym-back | sticker1, sticker2, sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | — |
| 8 | dad-cafe | sticker1, sticker2, sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | — |
| 9 | grandma-recipe | sticker1, sticker2, sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | — |
| 10 | exam-nerves | sticker1, sticker2, sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | — |
| 11 | lunch-sam | sticker1, sticker2, sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | — |
| 12 | gym-back | sticker1, sticker2, sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | — |
| 13 | dad-cafe | sticker1, sticker2, sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | — |
| 14 | grandma-recipe | sticker1, sticker2, sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | — |
| 15 | exam-nerves | sticker1, sticker2, sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | — |

## Lunch with Sam

> had lunch with sam today at that little ramen place. we haven't properly caught up in like months. she said yes to the trip!! we're actually going to lisbon in march. still can't believe it.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 5/5 | failed | label | — | Sticker rules still failed after the copy retry. | 5.52s | 0 | text has 52 characters (allowed 2–20); text has 11 words (max 4); text exceeds 12 characters on a line |
| 2 | 5/5 | failed | label | — | Sticker rules still failed after the copy retry. | 5.25s | 0 | text has 52 characters (allowed 2–20); text has 11 words (max 4); text exceeds 12 characters on a line |
| 3 | 5/5 | failed | label | — | Sticker rules still failed after the copy retry. | 5.26s | 0 | text has 52 characters (allowed 2–20); text has 11 words (max 4); text exceeds 12 characters on a line |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | sticker3 |  | text has 0 characters (allowed 2–20); text must have text on every line | 2.43s | 1154 | 0 |
| 1 | 2 | copy rewrite | failed | sticker3 | Lunch with Sam at ramen place.\|Trip to Lisbon in March. | text has 54 characters (allowed 2–20); text has 11 words (max 4); text exceeds 12 characters on a line | 0.78s | 347 | 0 |
| 1 | 3 | copy rewrite | failed | sticker3 | Lunch with Sam at ramen place\|Trip to Lisbon in March | text has 52 characters (allowed 2–20); text has 11 words (max 4); text exceeds 12 characters on a line | 0.77s | 373 | 0 |
| 1 | 4 | copy rewrite | failed | sticker3 | Lunch with Sam at ramen place\|Trip to Lisbon in March | text has 52 characters (allowed 2–20); text has 11 words (max 4); text exceeds 12 characters on a line | 0.79s | 373 | 0 |
| 1 | 5 | copy rewrite | failed | sticker3 | Lunch with Sam at ramen place\|Trip to Lisbon in March | text has 52 characters (allowed 2–20); text has 11 words (max 4); text exceeds 12 characters on a line | 0.75s | 373 | 0 |
| 2 | 1 | generation with inline catalog | failed | sticker3 |  | text has 0 characters (allowed 2–20); text must have text on every line | 2.26s | 1150 | 0 |
| 2 | 2 | copy rewrite | failed | sticker3 | Lunch with Sam at ramen place.\|Trip to Lisbon in March. | text has 54 characters (allowed 2–20); text has 11 words (max 4); text exceeds 12 characters on a line | 0.74s | 347 | 0 |
| 2 | 3 | copy rewrite | failed | sticker3 | Lunch with Sam at ramen place\|Trip to Lisbon in March | text has 52 characters (allowed 2–20); text has 11 words (max 4); text exceeds 12 characters on a line | 0.75s | 373 | 0 |
| 2 | 4 | copy rewrite | failed | sticker3 | Lunch with Sam at ramen place\|Trip to Lisbon in March | text has 52 characters (allowed 2–20); text has 11 words (max 4); text exceeds 12 characters on a line | 0.76s | 373 | 0 |
| 2 | 5 | copy rewrite | failed | sticker3 | Lunch with Sam at ramen place\|Trip to Lisbon in March | text has 52 characters (allowed 2–20); text has 11 words (max 4); text exceeds 12 characters on a line | 0.75s | 373 | 0 |
| 3 | 1 | generation with inline catalog | failed | sticker3 |  | text has 0 characters (allowed 2–20); text must have text on every line | 2.27s | 1152 | 0 |
| 3 | 2 | copy rewrite | failed | sticker3 | lunch with Sam at ramen place\|trip to Lisbon in March | text has 52 characters (allowed 2–20); text has 11 words (max 4); text exceeds 12 characters on a line | 0.74s | 345 | 0 |
| 3 | 3 | copy rewrite | failed | sticker3 | lunch with Sam at ramen place\|trip to Lisbon in March | text has 52 characters (allowed 2–20); text has 11 words (max 4); text exceeds 12 characters on a line | 0.75s | 373 | 0 |
| 3 | 4 | copy rewrite | failed | sticker3 | lunch with Sam at ramen place\|trip to Lisbon in March | text has 52 characters (allowed 2–20); text has 11 words (max 4); text exceeds 12 characters on a line | 0.76s | 373 | 0 |
| 3 | 5 | copy rewrite | failed | sticker3 | lunch with Sam at ramen place\|trip to Lisbon in March | text has 52 characters (allowed 2–20); text has 11 words (max 4); text exceeds 12 characters on a line | 0.75s | 373 | 0 |

## Back at the gym

> first time back at the gym in like six weeks. legs are jelly. i almost turned around in the car park but i went in. did the whole thing. i'm gonna be so sore tomorrow but whatever.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 5/5 | failed | label | — | Sticker rules still failed after the copy retry. | 5.01s | 0 | text has 42 characters (allowed 2–20); text has 10 words (max 4); text exceeds 12 characters on a line |
| 2 | 5/5 | failed | label | — | Sticker rules still failed after the copy retry. | 5.01s | 0 | text has 36 characters (allowed 2–20); text has 9 words (max 4); text exceeds 12 characters on a line |
| 3 | 5/5 | failed | label | — | Sticker rules still failed after the copy retry. | 5.17s | 0 | text has 42 characters (allowed 2–20); text has 10 words (max 4); text exceeds 12 characters on a line |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | sticker3 |  | text has 0 characters (allowed 2–20); text must have text on every line | 2.07s | 1147 | 0 |
| 1 | 2 | copy rewrite | failed | sticker3 | first back at gym in 6 weeks\|legs are jelly | text has 42 characters (allowed 2–20); text has 10 words (max 4); text exceeds 12 characters on a line | 0.73s | 342 | 0 |
| 1 | 3 | copy rewrite | failed | sticker3 | first back at gym in 6 weeks\|legs are jelly | text has 42 characters (allowed 2–20); text has 10 words (max 4); text exceeds 12 characters on a line | 0.73s | 370 | 0 |
| 1 | 4 | copy rewrite | failed | sticker3 | first back at gym in 6 weeks\|legs are jelly | text has 42 characters (allowed 2–20); text has 10 words (max 4); text exceeds 12 characters on a line | 0.75s | 370 | 0 |
| 1 | 5 | copy rewrite | failed | sticker3 | first back at gym in 6 weeks\|legs are jelly | text has 42 characters (allowed 2–20); text has 10 words (max 4); text exceeds 12 characters on a line | 0.73s | 370 | 0 |
| 2 | 1 | generation with inline catalog | failed | sticker3 |  | text has 0 characters (allowed 2–20); text must have text on every line | 2.07s | 1147 | 0 |
| 2 | 2 | copy rewrite | failed | sticker3 | Back at gym in 6 weeks.\|Legs are jelly. | text has 38 characters (allowed 2–20); text has 9 words (max 4); text exceeds 12 characters on a line | 0.74s | 344 | 0 |
| 2 | 3 | copy rewrite | failed | sticker3 | Back at gym in 6 weeks\|Legs are jelly | text has 36 characters (allowed 2–20); text has 9 words (max 4); text exceeds 12 characters on a line | 0.74s | 369 | 0 |
| 2 | 4 | copy rewrite | failed | sticker3 | Back at gym in 6 weeks\|Legs are jelly | text has 36 characters (allowed 2–20); text has 9 words (max 4); text exceeds 12 characters on a line | 0.74s | 369 | 0 |
| 2 | 5 | copy rewrite | failed | sticker3 | Back at gym in 6 weeks\|Legs are jelly | text has 36 characters (allowed 2–20); text has 9 words (max 4); text exceeds 12 characters on a line | 0.73s | 369 | 0 |
| 3 | 1 | generation with inline catalog | failed | sticker3 |  | text has 0 characters (allowed 2–20); text must have text on every line | 2.20s | 1145 | 0 |
| 3 | 2 | copy rewrite | failed | sticker3 | first back at gym in 6 weeks\|legs are jelly | text has 42 characters (allowed 2–20); text has 10 words (max 4); text exceeds 12 characters on a line | 0.75s | 342 | 0 |
| 3 | 3 | copy rewrite | failed | sticker3 | first back at gym in 6 weeks\|legs are jelly | text has 42 characters (allowed 2–20); text has 10 words (max 4); text exceeds 12 characters on a line | 0.74s | 370 | 0 |
| 3 | 4 | copy rewrite | failed | sticker3 | first back at gym in 6 weeks\|legs are jelly | text has 42 characters (allowed 2–20); text has 10 words (max 4); text exceeds 12 characters on a line | 0.74s | 370 | 0 |
| 3 | 5 | copy rewrite | failed | sticker3 | first back at gym in 6 weeks\|legs are jelly | text has 42 characters (allowed 2–20); text has 10 words (max 4); text exceeds 12 characters on a line | 0.73s | 370 | 0 |

## Coffee with dad

> took dad to the new cafe on the corner. he tried oat milk for the first time. he did not like it. he made a face i've never seen before. we laughed about it the whole walk home.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 5/5 | failed | label | — | Sticker rules still failed after the copy retry. | 5.59s | 0 | text has 49 characters (allowed 2–20); text has 11 words (max 4); text exceeds 12 characters on a line |
| 2 | 5/5 | failed | label | — | Sticker rules still failed after the copy retry. | 5.25s | 0 | text has 25 characters (allowed 2–20); text has 5 words (max 4); text exceeds 12 characters on a line |
| 3 | 5/5 | failed | label | — | Sticker rules still failed after the copy retry. | 4.96s | 0 | text has 33 characters (allowed 2–20); text has 8 words (max 4); text exceeds 12 characters on a line |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | sticker3 |  | text has 0 characters (allowed 2–20); text must have text on every line | 2.41s | 1150 | 0 |
| 1 | 2 | copy rewrite | failed | sticker3 | took dad to new cafe\|dad tried oat milk, made face | text has 49 characters (allowed 2–20); text has 11 words (max 4); text exceeds 12 characters on a line | 0.81s | 345 | 0 |
| 1 | 3 | copy rewrite | failed | sticker3 | took dad to new cafe\|dad made face, laughed home | text has 47 characters (allowed 2–20); text has 10 words (max 4); text exceeds 12 characters on a line | 0.82s | 372 | 0 |
| 1 | 4 | copy rewrite | failed | sticker3 | took dad to new cafe\|dad made face, laughed home | text has 47 characters (allowed 2–20); text has 10 words (max 4); text exceeds 12 characters on a line | 0.74s | 371 | 0 |
| 1 | 5 | copy rewrite | failed | sticker3 | took dad to new cafe\|dad tried oat milk, made face | text has 49 characters (allowed 2–20); text has 11 words (max 4); text exceeds 12 characters on a line | 0.81s | 373 | 0 |
| 2 | 1 | generation with inline catalog | failed | sticker3 | Dad made a face\|It was funny | text has 27 characters (allowed 2–20); text has 7 words (max 4); text exceeds 12 characters on a line | 2.78s | 1160 | 0 |
| 2 | 2 | copy rewrite | failed | sticker3 | Dad reacted\|It was funny | text has 23 characters (allowed 2–20); text has 5 words (max 4) | 0.58s | 348 | 0 |
| 2 | 3 | copy rewrite | failed | sticker3 | Dad reacted\|Tried oat milk, made face | text has 36 characters (allowed 2–20); text has 7 words (max 4); text exceeds 12 characters on a line | 0.69s | 337 | 0 |
| 2 | 4 | copy rewrite | failed | sticker3 | Dad reacted\|Tried oat milk, made face | text has 36 characters (allowed 2–20); text has 7 words (max 4); text exceeds 12 characters on a line | 0.61s | 350 | 0 |
| 2 | 5 | copy rewrite | failed | sticker3 | Dad reacted\|Tried oat milk | text has 25 characters (allowed 2–20); text has 5 words (max 4); text exceeds 12 characters on a line | 0.58s | 354 | 0 |
| 3 | 1 | generation with inline catalog | failed | sticker3 |  | text has 0 characters (allowed 2–20); text must have text on every line | 2.12s | 1140 | 0 |
| 3 | 2 | copy rewrite | failed | sticker3 | took dad to new cafe\|dad tried oat milk, made face | text has 49 characters (allowed 2–20); text has 11 words (max 4); text exceeds 12 characters on a line | 0.78s | 345 | 0 |
| 3 | 3 | copy rewrite | failed | sticker3 | took dad to new cafe\|dad made face | text has 33 characters (allowed 2–20); text has 8 words (max 4); text exceeds 12 characters on a line | 0.72s | 366 | 0 |
| 3 | 4 | copy rewrite | failed | sticker3 | took dad to new cafe\|dad made face | text has 33 characters (allowed 2–20); text has 8 words (max 4); text exceeds 12 characters on a line | 0.66s | 361 | 0 |
| 3 | 5 | copy rewrite | failed | sticker3 | took dad to new cafe\|dad made face | text has 33 characters (allowed 2–20); text has 8 words (max 4); text exceeds 12 characters on a line | 0.68s | 361 | 0 |

## Grandma's recipe (bittersweet)

> i made nani's dal today. first time since she passed. i had her handwriting on the card, the little notes in the margins. it didn't taste exactly like hers but it was close. i cried a bit. it was nice though, like she was in the kitchen.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 1/5 | guardrail | — | — | May contain sensitive content | 0.20s | 0 | model guardrail |
| 2 | 1/5 | guardrail | — | — | May contain sensitive content | 0.19s | 0 | model guardrail |
| 3 | 1/5 | guardrail | — | — | May contain sensitive content | 0.19s | 0 | model guardrail |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | — | — | May contain sensitive content | 0.20s | 0 | 0 |
| 2 | 1 | generation with inline catalog | failed | — | — | May contain sensitive content | 0.19s | 0 | 0 |
| 3 | 1 | generation with inline catalog | failed | — | — | May contain sensitive content | 0.19s | 0 | 0 |

## Exam tomorrow

> exam tomorrow. i've done what i can i think. my brain feels full. trying to just go to bed early and not open the notes again. okay. okay. it's fine.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 5/5 | failed | label | — | Sticker rules still failed after the copy retry. | 4.90s | 0 | text has 47 characters (allowed 2–20); text has 8 words (max 4); text exceeds 12 characters on a line |
| 2 | 5/5 | failed | label | — | Sticker rules still failed after the copy retry. | 4.90s | 0 | text has 43 characters (allowed 2–20); text has 7 words (max 4); text exceeds 12 characters on a line |
| 3 | 5/5 | failed | label | — | Sticker rules still failed after the copy retry. | 4.89s | 0 | text has 52 characters (allowed 2–20); text has 9 words (max 4); text exceeds 12 characters on a line |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | sticker3 |  | text has 0 characters (allowed 2–20); text must have text on every line | 1.98s | 1138 | 0 |
| 1 | 2 | copy rewrite | failed | sticker3 | exam tomorrow\|brain full, sleep early | text has 36 characters (allowed 2–20); text has 6 words (max 4); text exceeds 12 characters on a line | 0.73s | 341 | 0 |
| 1 | 3 | copy rewrite | failed | sticker3 | exam tomorrow, brain full\|sleep early, it's fine | text has 47 characters (allowed 2–20); text has 8 words (max 4); text exceeds 12 characters on a line | 0.81s | 364 | 0 |
| 1 | 4 | copy rewrite | failed | sticker3 | exam tomorrow, brain full\|sleep early, it's fine | text has 47 characters (allowed 2–20); text has 8 words (max 4); text exceeds 12 characters on a line | 0.69s | 369 | 0 |
| 1 | 5 | copy rewrite | failed | sticker3 | exam tomorrow, brain full\|sleep early, it's fine | text has 47 characters (allowed 2–20); text has 8 words (max 4); text exceeds 12 characters on a line | 0.69s | 369 | 0 |
| 2 | 1 | generation with inline catalog | failed | sticker3 |  | text has 0 characters (allowed 2–20); text must have text on every line | 2.06s | 1140 | 0 |
| 2 | 2 | copy rewrite | failed | sticker3 | exam tomorrow\|brain full, sleep early | text has 36 characters (allowed 2–20); text has 6 words (max 4); text exceeds 12 characters on a line | 0.71s | 341 | 0 |
| 2 | 3 | copy rewrite | failed | sticker3 | exam tomorrow, brain full\|sleep early, okay. | text has 43 characters (allowed 2–20); text has 7 words (max 4); text exceeds 12 characters on a line | 0.79s | 360 | 0 |
| 2 | 4 | copy rewrite | failed | sticker3 | exam tomorrow, brain full\|sleep early, okay. | text has 43 characters (allowed 2–20); text has 7 words (max 4); text exceeds 12 characters on a line | 0.67s | 362 | 0 |
| 2 | 5 | copy rewrite | failed | sticker3 | exam tomorrow, brain full\|sleep early, okay. | text has 43 characters (allowed 2–20); text has 7 words (max 4); text exceeds 12 characters on a line | 0.67s | 362 | 0 |
| 3 | 1 | generation with inline catalog | failed | sticker3 |  | text has 0 characters (allowed 2–20); text must have text on every line | 2.03s | 1142 | 0 |
| 3 | 2 | copy rewrite | failed | sticker3 | exam tomorrow\|brain full, sleep early | text has 36 characters (allowed 2–20); text has 6 words (max 4); text exceeds 12 characters on a line | 0.71s | 341 | 0 |
| 3 | 3 | copy rewrite | failed | sticker3 | exam tomorrow, brain full\|sleep early, not open notes | text has 52 characters (allowed 2–20); text has 9 words (max 4); text exceeds 12 characters on a line | 0.74s | 362 | 0 |
| 3 | 4 | copy rewrite | failed | sticker3 | exam tomorrow, brain full\|sleep early, not open notes | text has 52 characters (allowed 2–20); text has 9 words (max 4); text exceeds 12 characters on a line | 0.71s | 366 | 0 |
| 3 | 5 | copy rewrite | failed | sticker3 | exam tomorrow, brain full\|sleep early, not open notes | text has 52 characters (allowed 2–20); text has 9 words (max 4); text exceeds 12 characters on a line | 0.70s | 366 | 0 |
