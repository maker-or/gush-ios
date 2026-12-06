# Sticker picks, on-device model

2026-11-29T14-44-32Z · improved · context 8192 tokens · instructions + tool schema 125 tokens · catalog 581 tokens · order: sticker1=candy, sticker2=chrome, sticker3=label, sticker4=diecut, sticker5=pixel, sticker6=disc, sticker7=badge, sticker8=collage, sticker9=texts, sticker10=arcade · rolling seven-day history, 1 attempts per simulated day

```
runs: 15 · failed: 3 · skipped, no eligible styles: 0
within the sticker's rules: 0/15
called the catalog tool: 0/15 · exactly once: 0 · total calls: 0
model sessions: 63 · retry sessions: 48 · still failing at 5 chances: 0 · guardrail stops: 3
passes by attempt: attempt 5 → 12
first-pass time: median 2.00s · max 3.08s · 15 attempts
retry session time: median 0.72s · max 0.80s · 48 attempts
total time for model attempts: median 4.73s · max 6.05s · 15 attempts · sum 60.02s
time to a valid sticker: median 4.95s · max 6.05s · 12 attempts
first-pass tokens for returned picks: mean 1145 · max 1154 of 8192 (14%)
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
| 1 | 5/5 | passed on 5 | label | Lunch with Sam at ramen place\|Trip to Lisbon in March | You finally realized you'd be going to Lisbon in March after months of silence. | 6.05s | 0 | text has 52 characters (allowed 2–20); text has 11 words (max 4); text exceeds 12 characters on a line |
| 2 | 5/5 | passed on 5 | label | lunch with Sam at ramen place\|trip to Lisbon in March | You still can't believe you're going to Lisbon in March. | 5.03s | 0 | text has 52 characters (allowed 2–20); text has 11 words (max 4); text exceeds 12 characters on a line |
| 3 | 5/5 | passed on 5 | label | lunch with Sam at ramen place\|trip to Lisbon in March | You still can't believe we're going to Lisbon in March. | 4.93s | 0 | text has 52 characters (allowed 2–20); text has 11 words (max 4); text exceeds 12 characters on a line |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | sticker3 |  | text has 0 characters (allowed 2–20); text must have text on every line | 3.08s | 1154 | 0 |
| 1 | 2 | copy rewrite | failed | sticker3 | Lunch with Sam at ramen place.\|Trip to Lisbon in March. | text has 54 characters (allowed 2–20); text has 11 words (max 4); text exceeds 12 characters on a line | 0.73s | 347 | 0 |
| 1 | 3 | copy rewrite | failed | sticker3 | Lunch with Sam at ramen place.\|Trip to Lisbon in March. | text has 54 characters (allowed 2–20); text has 11 words (max 4); text exceeds 12 characters on a line | 0.77s | 375 | 0 |
| 1 | 4 | copy rewrite | failed | sticker3 | Lunch with Sam at ramen place.\|Trip to Lisbon in March. | text has 54 characters (allowed 2–20); text has 11 words (max 4); text exceeds 12 characters on a line | 0.74s | 375 | 0 |
| 1 | 5 | copy rewrite | failed | sticker3 | Lunch with Sam at ramen place\|Trip to Lisbon in March | text has 52 characters (allowed 2–20); text has 11 words (max 4); text exceeds 12 characters on a line | 0.73s | 373 | 0 |
| 2 | 1 | generation with inline catalog | failed | sticker3 |  | text has 0 characters (allowed 2–20); text must have text on every line | 2.10s | 1150 | 0 |
| 2 | 2 | copy rewrite | failed | sticker3 | lunch with Sam at ramen place\|trip to Lisbon in March | text has 52 characters (allowed 2–20); text has 11 words (max 4); text exceeds 12 characters on a line | 0.72s | 345 | 0 |
| 2 | 3 | copy rewrite | failed | sticker3 | lunch with Sam at ramen place\|trip to Lisbon in March | text has 52 characters (allowed 2–20); text has 11 words (max 4); text exceeds 12 characters on a line | 0.73s | 373 | 0 |
| 2 | 4 | copy rewrite | failed | sticker3 | lunch with Sam at ramen place\|trip to Lisbon in March | text has 52 characters (allowed 2–20); text has 11 words (max 4); text exceeds 12 characters on a line | 0.73s | 373 | 0 |
| 2 | 5 | copy rewrite | failed | sticker3 | lunch with Sam at ramen place\|trip to Lisbon in March | text has 52 characters (allowed 2–20); text has 11 words (max 4); text exceeds 12 characters on a line | 0.74s | 373 | 0 |
| 3 | 1 | generation with inline catalog | failed | sticker3 |  | text has 0 characters (allowed 2–20); text must have text on every line | 2.01s | 1150 | 0 |
| 3 | 2 | copy rewrite | failed | sticker3 | lunch with Sam at ramen place\|trip to Lisbon in March | text has 52 characters (allowed 2–20); text has 11 words (max 4); text exceeds 12 characters on a line | 0.72s | 345 | 0 |
| 3 | 3 | copy rewrite | failed | sticker3 | lunch with Sam at ramen place\|trip to Lisbon in March | text has 52 characters (allowed 2–20); text has 11 words (max 4); text exceeds 12 characters on a line | 0.74s | 373 | 0 |
| 3 | 4 | copy rewrite | failed | sticker3 | lunch with Sam at ramen place\|trip to Lisbon in March | text has 52 characters (allowed 2–20); text has 11 words (max 4); text exceeds 12 characters on a line | 0.74s | 373 | 0 |
| 3 | 5 | copy rewrite | failed | sticker3 | lunch with Sam at ramen place\|trip to Lisbon in March | text has 52 characters (allowed 2–20); text has 11 words (max 4); text exceeds 12 characters on a line | 0.73s | 373 | 0 |

## Back at the gym

> first time back at the gym in like six weeks. legs are jelly. i almost turned around in the car park but i went in. did the whole thing. i'm gonna be so sore tomorrow but whatever.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 5/5 | passed on 5 | label | back at gym in six weeks\|legs are jelly | You returned to the gym after six weeks, feeling weak but pushing through the workout. | 4.68s | 0 | text has 38 characters (allowed 2–20); text has 9 words (max 4); text exceeds 12 characters on a line |
| 2 | 5/5 | passed on 5 | label | first back at gym in 6 weeks\|legs are jelly | You returned to the gym after six weeks, feeling weak and nearly turning back but pushing through the workout. | 4.97s | 0 | text has 42 characters (allowed 2–20); text has 10 words (max 4); text exceeds 12 characters on a line |
| 3 | 5/5 | passed on 5 | label | Back at gym after 6 weeks\|Legs are jelly, did the whole thing | You returned to the gym after six weeks, feeling weak but pushing through the workout. | 5.07s | 0 | text has 60 characters (allowed 2–20); text has 13 words (max 4); text exceeds 12 characters on a line |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | sticker3 |  | text has 0 characters (allowed 2–20); text must have text on every line | 2.02s | 1147 | 0 |
| 1 | 2 | copy rewrite | failed | sticker3 | back at gym in six weeks\|legs are jelly | text has 38 characters (allowed 2–20); text has 9 words (max 4); text exceeds 12 characters on a line | 0.63s | 338 | 0 |
| 1 | 3 | copy rewrite | failed | sticker3 | back at gym in six weeks\|legs are jelly | text has 38 characters (allowed 2–20); text has 9 words (max 4); text exceeds 12 characters on a line | 0.68s | 363 | 0 |
| 1 | 4 | copy rewrite | failed | sticker3 | back at gym in six weeks\|legs are jelly | text has 38 characters (allowed 2–20); text has 9 words (max 4); text exceeds 12 characters on a line | 0.68s | 363 | 0 |
| 1 | 5 | copy rewrite | failed | sticker3 | back at gym in six weeks\|legs are jelly | text has 38 characters (allowed 2–20); text has 9 words (max 4); text exceeds 12 characters on a line | 0.67s | 363 | 0 |
| 2 | 1 | generation with inline catalog | failed | sticker3 |  | text has 0 characters (allowed 2–20); text must have text on every line | 2.15s | 1145 | 0 |
| 2 | 2 | copy rewrite | failed | sticker3 | first back at gym in 6 weeks\|legs are jelly | text has 42 characters (allowed 2–20); text has 10 words (max 4); text exceeds 12 characters on a line | 0.73s | 342 | 0 |
| 2 | 3 | copy rewrite | failed | sticker3 | first back at gym in 6 weeks\|legs are jelly | text has 42 characters (allowed 2–20); text has 10 words (max 4); text exceeds 12 characters on a line | 0.70s | 370 | 0 |
| 2 | 4 | copy rewrite | failed | sticker3 | first back at gym in 6 weeks\|legs are jelly | text has 42 characters (allowed 2–20); text has 10 words (max 4); text exceeds 12 characters on a line | 0.70s | 370 | 0 |
| 2 | 5 | copy rewrite | failed | sticker3 | first back at gym in 6 weeks\|legs are jelly | text has 42 characters (allowed 2–20); text has 10 words (max 4); text exceeds 12 characters on a line | 0.70s | 370 | 0 |
| 3 | 1 | generation with inline catalog | failed | sticker3 |  | text has 0 characters (allowed 2–20); text must have text on every line | 1.99s | 1147 | 0 |
| 3 | 2 | copy rewrite | failed | sticker3 | Back at gym after 6 weeks.\|Legs are jelly, did the whole thing. | text has 62 characters (allowed 2–20); text has 13 words (max 4); text exceeds 12 characters on a line | 0.76s | 354 | 0 |
| 3 | 3 | copy rewrite | failed | sticker3 | Back at gym after 6 weeks\|Legs are jelly, did the whole thing | text has 60 characters (allowed 2–20); text has 13 words (max 4); text exceeds 12 characters on a line | 0.76s | 385 | 0 |
| 3 | 4 | copy rewrite | failed | sticker3 | Back at gym after 6 weeks\|Legs are jelly, did the whole thing | text has 60 characters (allowed 2–20); text has 13 words (max 4); text exceeds 12 characters on a line | 0.78s | 385 | 0 |
| 3 | 5 | copy rewrite | failed | sticker3 | Back at gym after 6 weeks\|Legs are jelly, did the whole thing | text has 60 characters (allowed 2–20); text has 13 words (max 4); text exceeds 12 characters on a line | 0.78s | 385 | 0 |

## Coffee with dad

> took dad to the new cafe on the corner. he tried oat milk for the first time. he did not like it. he made a face i've never seen before. we laughed about it the whole walk home.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 5/5 | passed on 5 | label | took dad to new cafe\|dad made face on oat milk | You saw your dad react with a new expression after trying oat milk at the cafe. | 5.00s | 0 | text has 45 characters (allowed 2–20); text has 11 words (max 4); text exceeds 12 characters on a line |
| 2 | 5/5 | passed on 5 | label | took dad to new cafe\|dad made face | You saw your dad react with a new expression when he tried oat milk. | 4.66s | 0 | text has 33 characters (allowed 2–20); text has 8 words (max 4); text exceeds 12 characters on a line |
| 3 | 5/5 | passed on 5 | label | took dad to new cafe\|dad made face on oat milk | You saw your dad react with a new expression after trying oat milk at the new cafe. | 5.19s | 0 | text has 45 characters (allowed 2–20); text has 11 words (max 4); text exceeds 12 characters on a line |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | sticker3 |  | text has 0 characters (allowed 2–20); text must have text on every line | 2.08s | 1140 | 0 |
| 1 | 2 | copy rewrite | failed | sticker3 | took dad to new cafe\|dad tried oat milk, made face | text has 49 characters (allowed 2–20); text has 11 words (max 4); text exceeds 12 characters on a line | 0.76s | 345 | 0 |
| 1 | 3 | copy rewrite | failed | sticker3 | took dad to new cafe\|dad made face on oat milk | text has 45 characters (allowed 2–20); text has 11 words (max 4); text exceeds 12 characters on a line | 0.76s | 372 | 0 |
| 1 | 4 | copy rewrite | failed | sticker3 | took dad to new cafe\|dad made face on oat milk | text has 45 characters (allowed 2–20); text has 11 words (max 4); text exceeds 12 characters on a line | 0.69s | 371 | 0 |
| 1 | 5 | copy rewrite | failed | sticker3 | took dad to new cafe\|dad made face on oat milk | text has 45 characters (allowed 2–20); text has 11 words (max 4); text exceeds 12 characters on a line | 0.71s | 371 | 0 |
| 2 | 1 | generation with inline catalog | failed | sticker3 |  | text has 0 characters (allowed 2–20); text must have text on every line | 2.00s | 1146 | 0 |
| 2 | 2 | copy rewrite | failed | sticker3 | took dad to new cafe\|dad tried oat milk | text has 38 characters (allowed 2–20); text has 9 words (max 4); text exceeds 12 characters on a line | 0.67s | 339 | 0 |
| 2 | 3 | copy rewrite | failed | sticker3 | took dad to new cafe\|dad made face | text has 33 characters (allowed 2–20); text has 8 words (max 4); text exceeds 12 characters on a line | 0.70s | 362 | 0 |
| 2 | 4 | copy rewrite | failed | sticker3 | took dad to new cafe\|dad made face | text has 33 characters (allowed 2–20); text has 8 words (max 4); text exceeds 12 characters on a line | 0.62s | 361 | 0 |
| 2 | 5 | copy rewrite | failed | sticker3 | took dad to new cafe\|dad made face | text has 33 characters (allowed 2–20); text has 8 words (max 4); text exceeds 12 characters on a line | 0.66s | 361 | 0 |
| 3 | 1 | generation with inline catalog | failed | sticker3 |  | text has 0 characters (allowed 2–20); text must have text on every line | 2.15s | 1142 | 0 |
| 3 | 2 | copy rewrite | failed | sticker3 | took dad to new cafe\|dad made face, laughed home | text has 47 characters (allowed 2–20); text has 10 words (max 4); text exceeds 12 characters on a line | 0.80s | 343 | 0 |
| 3 | 3 | copy rewrite | failed | sticker3 | took dad to new cafe\|dad tried oat milk, made face | text has 49 characters (allowed 2–20); text has 11 words (max 4); text exceeds 12 characters on a line | 0.78s | 373 | 0 |
| 3 | 4 | copy rewrite | failed | sticker3 | took dad to new cafe\|dad made face on oat milk | text has 45 characters (allowed 2–20); text has 11 words (max 4); text exceeds 12 characters on a line | 0.77s | 372 | 0 |
| 3 | 5 | copy rewrite | failed | sticker3 | took dad to new cafe\|dad made face on oat milk | text has 45 characters (allowed 2–20); text has 11 words (max 4); text exceeds 12 characters on a line | 0.70s | 371 | 0 |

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
| 1 | 5/5 | passed on 5 | label | exam tomorrow, brain full\|sleep early, it's fine | You felt your brain overwhelmed after doing what you could for the exam. | 4.73s | 0 | text has 47 characters (allowed 2–20); text has 8 words (max 4); text exceeds 12 characters on a line |
| 2 | 5/5 | passed on 5 | label | exam tomorrow. brain full\|go to bed early. | You felt your brain was full after doing what you could for the exam. | 4.61s | 0 | text has 41 characters (allowed 2–20); text has 8 words (max 4); text exceeds 12 characters on a line |
| 3 | 5/5 | passed on 5 | label | exam tomorrow, brain full\|sleep early, okay | You felt your brain was full after doing what you could for the exam. | 4.52s | 0 | text has 42 characters (allowed 2–20); text has 7 words (max 4); text exceeds 12 characters on a line |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | sticker3 |  | text has 0 characters (allowed 2–20); text must have text on every line | 1.93s | 1140 | 0 |
| 1 | 2 | copy rewrite | failed | sticker3 | exam tomorrow\|brain full, sleep early | text has 36 characters (allowed 2–20); text has 6 words (max 4); text exceeds 12 characters on a line | 0.68s | 341 | 0 |
| 1 | 3 | copy rewrite | failed | sticker3 | exam tomorrow, brain full\|sleep early, it's fine | text has 47 characters (allowed 2–20); text has 8 words (max 4); text exceeds 12 characters on a line | 0.77s | 364 | 0 |
| 1 | 4 | copy rewrite | failed | sticker3 | exam tomorrow, brain full\|sleep early, it's fine | text has 47 characters (allowed 2–20); text has 8 words (max 4); text exceeds 12 characters on a line | 0.67s | 369 | 0 |
| 1 | 5 | copy rewrite | failed | sticker3 | exam tomorrow, brain full\|sleep early, it's fine | text has 47 characters (allowed 2–20); text has 8 words (max 4); text exceeds 12 characters on a line | 0.68s | 369 | 0 |
| 2 | 1 | generation with inline catalog | failed | sticker3 |  | text has 0 characters (allowed 2–20); text must have text on every line | 1.92s | 1142 | 0 |
| 2 | 2 | copy rewrite | failed | sticker3 | exam tomorrow. brain full.\|go to bed early. | text has 42 characters (allowed 2–20); text has 8 words (max 4); text exceeds 12 characters on a line | 0.75s | 337 | 0 |
| 2 | 3 | copy rewrite | failed | sticker3 | exam tomorrow. brain full\|go to bed early. | text has 41 characters (allowed 2–20); text has 8 words (max 4); text exceeds 12 characters on a line | 0.68s | 362 | 0 |
| 2 | 4 | copy rewrite | failed | sticker3 | exam tomorrow. brain full\|go to bed early. | text has 41 characters (allowed 2–20); text has 8 words (max 4); text exceeds 12 characters on a line | 0.63s | 362 | 0 |
| 2 | 5 | copy rewrite | failed | sticker3 | exam tomorrow. brain full\|go to bed early. | text has 41 characters (allowed 2–20); text has 8 words (max 4); text exceeds 12 characters on a line | 0.63s | 362 | 0 |
| 3 | 1 | generation with inline catalog | failed | sticker3 |  | text has 0 characters (allowed 2–20); text must have text on every line | 1.93s | 1142 | 0 |
| 3 | 2 | copy rewrite | failed | sticker3 | exam tomorrow\|brain full, sleep early | text has 36 characters (allowed 2–20); text has 6 words (max 4); text exceeds 12 characters on a line | 0.68s | 341 | 0 |
| 3 | 3 | copy rewrite | failed | sticker3 | exam tomorrow, brain full\|sleep early, okay | text has 42 characters (allowed 2–20); text has 7 words (max 4); text exceeds 12 characters on a line | 0.72s | 358 | 0 |
| 3 | 4 | copy rewrite | failed | sticker3 | exam tomorrow, brain full\|sleep early, okay | text has 42 characters (allowed 2–20); text has 7 words (max 4); text exceeds 12 characters on a line | 0.60s | 360 | 0 |
| 3 | 5 | copy rewrite | failed | sticker3 | exam tomorrow, brain full\|sleep early, okay | text has 42 characters (allowed 2–20); text has 7 words (max 4); text exceeds 12 characters on a line | 0.60s | 360 | 0 |
