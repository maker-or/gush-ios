# Sticker picks, on-device model

2026-11-29T14-51-43Z · improved · context 8192 tokens · instructions + tool schema 189 tokens · catalog 581 tokens · order: sticker1=candy, sticker2=chrome, sticker3=label, sticker4=diecut, sticker5=pixel, sticker6=disc, sticker7=badge, sticker8=collage, sticker9=texts, sticker10=arcade · rolling seven-day history, 1 attempts per simulated day

```
runs: 15 · failed: 0 · skipped, no eligible styles: 0
within the sticker's rules: 6/15
called the catalog tool: 0/15 · exactly once: 0 · total calls: 0
model sessions: 54 · retry sessions: 39 · still failing at 5 chances: 0 · guardrail stops: 0
passes by attempt: attempt 1 → 4, attempt 2 → 1, attempt 3 → 1, attempt 5 → 9
first-pass time: median 1.79s · max 2.21s · 15 attempts
retry session time: median 0.66s · max 0.77s · 39 attempts
total time for model attempts: median 4.25s · max 4.78s · 15 attempts · sum 53.03s
time to a valid sticker: median 4.25s · max 4.78s · 15 attempts
first-pass tokens for returned picks: mean 1087 · max 1206 of 8192 (14%)
```

## Style eligibility

| day | note | eligible IDs before the pick | displayed material |
|---|---|---|---|
| 1 | lunch-sam | sticker1, sticker2, sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | — |
| 2 | gym-back | sticker1, sticker2, sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | — |
| 3 | dad-cafe | sticker1, sticker2, sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | chrome |
| 4 | grandma-recipe | sticker1, sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | diecut |
| 5 | exam-nerves | sticker1, sticker3, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | — |
| 6 | lunch-sam | sticker1, sticker3, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | — |
| 7 | gym-back | sticker1, sticker3, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | — |
| 8 | dad-cafe | sticker1, sticker3, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | — |
| 9 | grandma-recipe | sticker1, sticker3, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | disc |
| 10 | exam-nerves | sticker1, sticker2, sticker3, sticker5, sticker7, sticker8, sticker9, sticker10 | candy |
| 11 | lunch-sam | sticker2, sticker3, sticker4, sticker5, sticker7, sticker8, sticker9, sticker10 | chrome |
| 12 | gym-back | sticker3, sticker4, sticker5, sticker7, sticker8, sticker9, sticker10 | — |
| 13 | dad-cafe | sticker3, sticker4, sticker5, sticker7, sticker8, sticker9, sticker10 | — |
| 14 | grandma-recipe | sticker3, sticker4, sticker5, sticker7, sticker8, sticker9, sticker10 | — |
| 15 | exam-nerves | sticker3, sticker4, sticker5, sticker7, sticker8, sticker9, sticker10 | label |

## Lunch with Sam

> had lunch with sam today at that little ramen place. we haven't properly caught up in like months. she said yes to the trip!! we're actually going to lisbon in march. still can't believe it.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 5/5 | passed on 5 | label | lunch with Sam\|trip to Lisbon | you're going to lisbon in march | 4.78s | 0 | text has 28 characters (allowed 2–20); text has 6 words (max 4); text exceeds 12 characters on a line |
| 2 | 5/5 | passed on 5 | label | Lunch with Sam at ramen place\|Trip to Lisbon in March | You confirmed the lisbon trip in march. | 4.56s | 0 | text has 52 characters (allowed 2–20); text has 11 words (max 4); text exceeds 12 characters on a line |
| 3 | 1/5 | passed on 1 | chrome | lisbon / yes! | you confirmed the lisbon trip | 1.79s | 0 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | sticker3 |  | text has 0 characters (allowed 2–20); text must have text on every line | 2.21s | 1202 | 0 |
| 1 | 2 | copy rewrite | failed | sticker3 | lunch with Sam today\|trip to Lisbon in March | text has 43 characters (allowed 2–20); text has 9 words (max 4); text exceeds 12 characters on a line | 0.75s | 367 | 0 |
| 1 | 3 | copy rewrite | failed | sticker3 | lunch with Sam today\|trip to Lisbon in March | text has 43 characters (allowed 2–20); text has 9 words (max 4); text exceeds 12 characters on a line | 0.65s | 392 | 0 |
| 1 | 4 | copy rewrite | failed | sticker3 | lunch with Sam\|trip to Lisbon | text has 28 characters (allowed 2–20); text has 6 words (max 4); text exceeds 12 characters on a line | 0.61s | 396 | 0 |
| 1 | 5 | copy rewrite | failed | sticker3 | lunch with Sam\|trip to Lisbon | text has 28 characters (allowed 2–20); text has 6 words (max 4); text exceeds 12 characters on a line | 0.55s | 393 | 0 |
| 2 | 1 | generation with inline catalog | failed | sticker3 |  | text has 0 characters (allowed 2–20); text must have text on every line | 1.70s | 1060 | 0 |
| 2 | 2 | copy rewrite | failed | sticker3 | Lunch with Sam at ramen place.\|Trip to Lisbon in March. | text has 54 characters (allowed 2–20); text has 11 words (max 4); text exceeds 12 characters on a line | 0.77s | 373 | 0 |
| 2 | 3 | copy rewrite | failed | sticker3 | Lunch with Sam at ramen place\|Trip to Lisbon in March | text has 52 characters (allowed 2–20); text has 11 words (max 4); text exceeds 12 characters on a line | 0.70s | 399 | 0 |
| 2 | 4 | copy rewrite | failed | sticker3 | Lunch with Sam at ramen place\|Trip to Lisbon in March | text has 52 characters (allowed 2–20); text has 11 words (max 4); text exceeds 12 characters on a line | 0.70s | 399 | 0 |
| 2 | 5 | copy rewrite | failed | sticker3 | Lunch with Sam at ramen place\|Trip to Lisbon in March | text has 52 characters (allowed 2–20); text has 11 words (max 4); text exceeds 12 characters on a line | 0.70s | 399 | 0 |
| 3 | 1 | generation with inline catalog | passed | sticker2 | lisbon / yes! |  | 1.79s | 1092 | 0 |

## Back at the gym

> first time back at the gym in like six weeks. legs are jelly. i almost turned around in the car park but i went in. did the whole thing. i'm gonna be so sore tomorrow but whatever.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 5/5 | passed on 5 | label | Back at gym\|Legs jelly | You returned to the gym after six weeks, feeling weak. | 4.54s | 0 | text has 21 characters (allowed 2–20); text has 5 words (max 4) |
| 2 | 5/5 | passed on 5 | label | Back at gym, legs jelly\|Did full session | You returned to the gym after six weeks, legs trembling with effort. | 4.56s | 0 | text has 39 characters (allowed 2–20); text has 8 words (max 4); text exceeds 12 characters on a line |
| 3 | 5/5 | passed on 5 | label | back at gym, legs jelly\|did full session | You returned to the gym after six weeks, legs weak but you stayed. | 4.33s | 0 | text has 39 characters (allowed 2–20); text has 8 words (max 4); text exceeds 12 characters on a line |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | sticker3 |  | text has 0 characters (allowed 2–20); text must have text on every line | 1.94s | 1199 | 0 |
| 1 | 2 | copy rewrite | failed | sticker3 | Back at gym, legs jelly\|Did full session | text has 39 characters (allowed 2–20); text has 8 words (max 4); text exceeds 12 characters on a line | 0.75s | 364 | 0 |
| 1 | 3 | copy rewrite | failed | sticker3 | Back at gym, legs jelly\|Did full session | text has 39 characters (allowed 2–20); text has 8 words (max 4); text exceeds 12 characters on a line | 0.64s | 389 | 0 |
| 1 | 4 | copy rewrite | failed | sticker3 | Back at gym, legs jelly\|Did full session | text has 39 characters (allowed 2–20); text has 8 words (max 4); text exceeds 12 characters on a line | 0.63s | 389 | 0 |
| 1 | 5 | copy rewrite | failed | sticker3 | Back at gym\|Legs jelly | text has 21 characters (allowed 2–20); text has 5 words (max 4) | 0.57s | 393 | 0 |
| 2 | 1 | generation with inline catalog | failed | sticker3 |  | text has 0 characters (allowed 2–20); text must have text on every line | 1.85s | 1065 | 0 |
| 2 | 2 | copy rewrite | failed | sticker3 | Back at gym, legs jelly.\|Did full session. | text has 41 characters (allowed 2–20); text has 8 words (max 4); text exceeds 12 characters on a line | 0.73s | 366 | 0 |
| 2 | 3 | copy rewrite | failed | sticker3 | Back at gym, legs jelly.\|Did full session. | text has 41 characters (allowed 2–20); text has 8 words (max 4); text exceeds 12 characters on a line | 0.66s | 391 | 0 |
| 2 | 4 | copy rewrite | failed | sticker3 | Back at gym, legs jelly.\|Did full session. | text has 41 characters (allowed 2–20); text has 8 words (max 4); text exceeds 12 characters on a line | 0.66s | 391 | 0 |
| 2 | 5 | copy rewrite | failed | sticker3 | Back at gym, legs jelly\|Did full session | text has 39 characters (allowed 2–20); text has 8 words (max 4); text exceeds 12 characters on a line | 0.66s | 389 | 0 |
| 3 | 1 | generation with inline catalog | failed | sticker3 |  | text has 0 characters (allowed 2–20); text must have text on every line | 1.71s | 1021 | 0 |
| 3 | 2 | copy rewrite | failed | sticker3 | back at gym, legs jelly\|did full session | text has 39 characters (allowed 2–20); text has 8 words (max 4); text exceeds 12 characters on a line | 0.74s | 364 | 0 |
| 3 | 3 | copy rewrite | failed | sticker3 | back at gym, legs jelly\|did full session | text has 39 characters (allowed 2–20); text has 8 words (max 4); text exceeds 12 characters on a line | 0.64s | 389 | 0 |
| 3 | 4 | copy rewrite | failed | sticker3 | back at gym, legs jelly\|did full session | text has 39 characters (allowed 2–20); text has 8 words (max 4); text exceeds 12 characters on a line | 0.62s | 389 | 0 |
| 3 | 5 | copy rewrite | failed | sticker3 | back at gym, legs jelly\|did full session | text has 39 characters (allowed 2–20); text has 8 words (max 4); text exceeds 12 characters on a line | 0.62s | 389 | 0 |

## Coffee with dad

> took dad to the new cafe on the corner. he tried oat milk for the first time. he did not like it. he made a face i've never seen before. we laughed about it the whole walk home.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 2/5 | passed on 2 | chrome | oat / made face | you saw dad's face after oat milk | 2.62s | 0 | ok |
| 2 | 5/5 | passed on 5 | label | took dad new cafe\|oat milk face | You saw your dad's strange face after oat milk. | 4.25s | 0 | text has 30 characters (allowed 2–20); text has 7 words (max 4); text exceeds 12 characters on a line |
| 3 | 5/5 | passed on 5 | label | took dad to new cafe\|dad made face | You saw your dad's shocked face after oat milk. | 4.43s | 0 | text has 33 characters (allowed 2–20); text has 8 words (max 4); text exceeds 12 characters on a line |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | sticker2 | oat / dad tried oat milk | secondText has 18 characters (allowed 2–10); secondText has 4 words (max 2) | 2.03s | 1206 | 0 |
| 1 | 2 | copy rewrite | passed | sticker2 | oat / made face |  | 0.59s | 409 | 0 |
| 2 | 1 | generation with inline catalog | failed | sticker3 |  | text has 0 characters (allowed 2–20); text must have text on every line | 1.79s | 1064 | 0 |
| 2 | 2 | copy rewrite | failed | sticker3 | took dad new cafe\|oat milk face | text has 30 characters (allowed 2–20); text has 7 words (max 4); text exceeds 12 characters on a line | 0.69s | 363 | 0 |
| 2 | 3 | copy rewrite | failed | sticker3 | took dad new cafe\|oat milk face | text has 30 characters (allowed 2–20); text has 7 words (max 4); text exceeds 12 characters on a line | 0.59s | 387 | 0 |
| 2 | 4 | copy rewrite | failed | sticker3 | took dad new cafe\|oat milk face | text has 30 characters (allowed 2–20); text has 7 words (max 4); text exceeds 12 characters on a line | 0.59s | 387 | 0 |
| 2 | 5 | copy rewrite | failed | sticker3 | took dad new cafe\|oat milk face | text has 30 characters (allowed 2–20); text has 7 words (max 4); text exceeds 12 characters on a line | 0.59s | 387 | 0 |
| 3 | 1 | generation with inline catalog | failed | sticker3 |  | text has 0 characters (allowed 2–20); text must have text on every line | 1.75s | 1022 | 0 |
| 3 | 2 | copy rewrite | failed | sticker3 | took dad to new cafe\|dad tried oat milk | text has 38 characters (allowed 2–20); text has 9 words (max 4); text exceeds 12 characters on a line | 0.69s | 365 | 0 |
| 3 | 3 | copy rewrite | failed | sticker3 | took dad to new cafe\|dad made face | text has 33 characters (allowed 2–20); text has 8 words (max 4); text exceeds 12 characters on a line | 0.68s | 388 | 0 |
| 3 | 4 | copy rewrite | failed | sticker3 | took dad to new cafe\|dad made face | text has 33 characters (allowed 2–20); text has 8 words (max 4); text exceeds 12 characters on a line | 0.65s | 387 | 0 |
| 3 | 5 | copy rewrite | failed | sticker3 | took dad to new cafe\|dad made face | text has 33 characters (allowed 2–20); text has 8 words (max 4); text exceeds 12 characters on a line | 0.66s | 387 | 0 |

## Grandma's recipe (bittersweet)

> i made nani's dal today. first time since she passed. i had her handwriting on the card, the little notes in the margins. it didn't taste exactly like hers but it was close. i cried a bit. it was nice though, like she was in the kitchen.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 3/5 | passed on 3 | diecut | Nani's dal | You made dal like she was in the kitchen. | 3.28s | 0 | ok |
| 2 | 1/5 | passed on 1 | disc | kitchen memory | You made dal like she was in the kitchen. | 1.80s | 0 | ok |
| 3 | 5/5 | passed on 5 | label | Nani's dal today\|Close, like she was | You cooked dal for Nani, feeling her presence in the kitchen. | 4.70s | 0 | text has 35 characters (allowed 2–20); text has 7 words (max 4); text exceeds 12 characters on a line |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | sticker4 | close, like you | text has 15 characters (allowed 2–14) | 1.86s | 1131 | 0 |
| 1 | 2 | copy rewrite | failed | sticker4 | Nani's dal today | text has 16 characters (allowed 2–14) | 0.73s | 397 | 0 |
| 1 | 3 | copy rewrite | passed | sticker4 | Nani's dal |  | 0.69s | 397 | 0 |
| 2 | 1 | generation with inline catalog | passed | sticker6 | kitchen memory |  | 1.80s | 1071 | 0 |
| 3 | 1 | generation with inline catalog | failed | sticker3 |  | text has 0 characters (allowed 2–20); text must have text on every line | 1.84s | 1033 | 0 |
| 3 | 2 | copy rewrite | failed | sticker3 | Nani's dal today.\|Close, like she was. | text has 37 characters (allowed 2–20); text has 7 words (max 4); text exceeds 12 characters on a line | 0.75s | 386 | 0 |
| 3 | 3 | copy rewrite | failed | sticker3 | Nani's dal today.\|Close, like she was. | text has 37 characters (allowed 2–20); text has 7 words (max 4); text exceeds 12 characters on a line | 0.67s | 413 | 0 |
| 3 | 4 | copy rewrite | failed | sticker3 | Nani's dal today\|Close, like she was | text has 35 characters (allowed 2–20); text has 7 words (max 4); text exceeds 12 characters on a line | 0.72s | 411 | 0 |
| 3 | 5 | copy rewrite | failed | sticker3 | Nani's dal today\|Close, like she was | text has 35 characters (allowed 2–20); text has 7 words (max 4); text exceeds 12 characters on a line | 0.71s | 411 | 0 |

## Exam tomorrow

> exam tomorrow. i've done what i can i think. my brain feels full. trying to just go to bed early and not open the notes again. okay. okay. it's fine.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 5/5 | passed on 5 | label | exam tomorrow\|brain full | you're tired but it's okay | 3.90s | 0 | text has 23 characters (allowed 2–20); text exceeds 12 characters on a line |
| 2 | 1/5 | passed on 1 | candy | brain full | Your brain feels full after trying your best for the exam. | 1.79s | 0 | ok |
| 3 | 1/5 | passed on 1 | label | I tried | You pushed hard today, now rest. | 1.71s | 0 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | sticker3 |  | text has 0 characters (allowed 2–20); text must have text on every line | 1.69s | 1056 | 0 |
| 1 | 2 | copy rewrite | failed | sticker3 | exam tomorrow\|brain full | text has 23 characters (allowed 2–20); text exceeds 12 characters on a line | 0.61s | 361 | 0 |
| 1 | 3 | copy rewrite | failed | sticker3 | exam tomorrow\|brain full | text has 23 characters (allowed 2–20); text exceeds 12 characters on a line | 0.53s | 354 | 0 |
| 1 | 4 | copy rewrite | failed | sticker3 | exam tomorrow\|brain full | text has 23 characters (allowed 2–20); text exceeds 12 characters on a line | 0.53s | 354 | 0 |
| 1 | 5 | copy rewrite | failed | sticker3 | exam tomorrow\|brain full | text has 23 characters (allowed 2–20); text exceeds 12 characters on a line | 0.53s | 354 | 0 |
| 2 | 1 | generation with inline catalog | passed | sticker1 | brain full |  | 1.79s | 1088 | 0 |
| 3 | 1 | generation with inline catalog | passed | sticker3 | I tried |  | 1.71s | 1006 | 0 |
