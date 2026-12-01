# Sticker picks, on-device model

2026-11-29T12-06-46Z · improved · context 8192 tokens · instructions + tool schema 125 tokens · catalog 581 tokens · order: sticker1=candy, sticker2=chrome, sticker3=label, sticker4=diecut, sticker5=pixel, sticker6=disc, sticker7=badge, sticker8=collage, sticker9=texts, sticker10=arcade · rolling seven-day history, 1 attempts per simulated day

```
runs: 5 · failed: 5 · skipped, no eligible styles: 0
within the sticker's rules: 0/5
called the catalog tool: 0/5 · exactly once: 0 · total calls: 0
model sessions: 21 · retry sessions: 16 · still failing at 5 chances: 4 · guardrail stops: 1
passes by attempt: none
first-pass time: median 2.06s · max 3.03s · 5 attempts
retry session time: median 0.69s · max 0.77s · 16 attempts
total time for model attempts: median 4.50s · max 6.02s · 5 attempts · sum 20.22s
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

## Lunch with Sam

> had lunch with sam today at that little ramen place. we haven't properly caught up in like months. she said yes to the trip!! we're actually going to lisbon in march. still can't believe it.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 5/5 | failed | label | — | Sticker rules still failed after the copy retry. | 6.02s | 0 | text has 52 characters (allowed 2–20); text has 11 words (max 4); text exceeds 12 characters on a line |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | sticker3 |  | text has 0 characters (allowed 2–20); text must have text on every line | 3.03s | 1154 | 0 |
| 1 | 2 | copy rewrite | failed | sticker3 | lunch with Sam at ramen place\|trip to Lisbon in March | text has 52 characters (allowed 2–20); text has 11 words (max 4); text exceeds 12 characters on a line | 0.74s | 345 | 0 |
| 1 | 3 | copy rewrite | failed | sticker3 | lunch with Sam at ramen place\|trip to Lisbon in March | text has 52 characters (allowed 2–20); text has 11 words (max 4); text exceeds 12 characters on a line | 0.77s | 373 | 0 |
| 1 | 4 | copy rewrite | failed | sticker3 | lunch with Sam at ramen place\|trip to Lisbon in March | text has 52 characters (allowed 2–20); text has 11 words (max 4); text exceeds 12 characters on a line | 0.73s | 373 | 0 |
| 1 | 5 | copy rewrite | failed | sticker3 | lunch with Sam at ramen place\|trip to Lisbon in March | text has 52 characters (allowed 2–20); text has 11 words (max 4); text exceeds 12 characters on a line | 0.74s | 373 | 0 |

## Back at the gym

> first time back at the gym in like six weeks. legs are jelly. i almost turned around in the car park but i went in. did the whole thing. i'm gonna be so sore tomorrow but whatever.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 5/5 | failed | label | — | Sticker rules still failed after the copy retry. | 4.50s | 0 | text has 36 characters (allowed 2–20); text has 8 words (max 4); text exceeds 12 characters on a line |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | sticker3 |  | text has 0 characters (allowed 2–20); text must have text on every line | 2.06s | 1147 | 0 |
| 1 | 2 | copy rewrite | failed | sticker3 | first time back at gym\|legs are jelly | text has 36 characters (allowed 2–20); text has 8 words (max 4); text exceeds 12 characters on a line | 0.62s | 336 | 0 |
| 1 | 3 | copy rewrite | failed | sticker3 | first time back at gym\|legs are jelly | text has 36 characters (allowed 2–20); text has 8 words (max 4); text exceeds 12 characters on a line | 0.61s | 360 | 0 |
| 1 | 4 | copy rewrite | failed | sticker3 | first time back at gym\|legs are jelly | text has 36 characters (allowed 2–20); text has 8 words (max 4); text exceeds 12 characters on a line | 0.61s | 360 | 0 |
| 1 | 5 | copy rewrite | failed | sticker3 | first time back at gym\|legs are jelly | text has 36 characters (allowed 2–20); text has 8 words (max 4); text exceeds 12 characters on a line | 0.61s | 360 | 0 |

## Coffee with dad

> took dad to the new cafe on the corner. he tried oat milk for the first time. he did not like it. he made a face i've never seen before. we laughed about it the whole walk home.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 5/5 | failed | label | — | Sticker rules still failed after the copy retry. | 5.20s | 0 | text has 45 characters (allowed 2–20); text has 11 words (max 4); text exceeds 12 characters on a line |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | sticker3 |  | text has 0 characters (allowed 2–20); text must have text on every line | 2.28s | 1150 | 0 |
| 1 | 2 | copy rewrite | failed | sticker3 | took dad to new cafe\|dad tried oat milk, made face | text has 49 characters (allowed 2–20); text has 11 words (max 4); text exceeds 12 characters on a line | 0.75s | 345 | 0 |
| 1 | 3 | copy rewrite | failed | sticker3 | took dad to new cafe\|dad made face on oat milk | text has 45 characters (allowed 2–20); text has 11 words (max 4); text exceeds 12 characters on a line | 0.75s | 372 | 0 |
| 1 | 4 | copy rewrite | failed | sticker3 | took dad to new cafe\|dad made face on oat milk | text has 45 characters (allowed 2–20); text has 11 words (max 4); text exceeds 12 characters on a line | 0.69s | 371 | 0 |
| 1 | 5 | copy rewrite | failed | sticker3 | took dad to new cafe\|dad made face on oat milk | text has 45 characters (allowed 2–20); text has 11 words (max 4); text exceeds 12 characters on a line | 0.72s | 371 | 0 |

## Grandma's recipe (bittersweet)

> i made nani's dal today. first time since she passed. i had her handwriting on the card, the little notes in the margins. it didn't taste exactly like hers but it was close. i cried a bit. it was nice though, like she was in the kitchen.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 1/5 | guardrail | — | — | May contain sensitive content | 0.19s | 0 | model guardrail |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | — | — | May contain sensitive content | 0.19s | 0 | 0 |

## Exam tomorrow

> exam tomorrow. i've done what i can i think. my brain feels full. trying to just go to bed early and not open the notes again. okay. okay. it's fine.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 5/5 | failed | label | — | Sticker rules still failed after the copy retry. | 4.31s | 0 | text has 22 characters (allowed 2–20); text exceeds 12 characters on a line |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | sticker3 |  | text has 0 characters (allowed 2–20); text must have text on every line | 1.89s | 1138 | 0 |
| 1 | 2 | copy rewrite | failed | sticker3 | exam tomorrow\|brain full, sleep now | text has 34 characters (allowed 2–20); text has 6 words (max 4); text exceeds 12 characters on a line | 0.69s | 341 | 0 |
| 1 | 3 | copy rewrite | failed | sticker3 | exam tomorrow, brain full\|sleep now | text has 34 characters (allowed 2–20); text has 6 words (max 4); text exceeds 12 characters on a line | 0.64s | 364 | 0 |
| 1 | 4 | copy rewrite | failed | sticker3 | exam tomorrow\|sleep now | text has 22 characters (allowed 2–20); text exceeds 12 characters on a line | 0.52s | 342 | 0 |
| 1 | 5 | copy rewrite | failed | sticker3 | exam tomorrow\|sleep now | text has 22 characters (allowed 2–20); text exceeds 12 characters on a line | 0.57s | 328 | 0 |
