# Sticker picks, on-device model

2026-11-29T07-30-34Z · improved · context 8192 tokens · instructions + tool schema 125 tokens · catalog 580 tokens · order: sticker1=candy, sticker2=chrome, sticker3=label, sticker4=diecut, sticker5=pixel, sticker6=disc, sticker7=badge, sticker8=collage, sticker9=texts, sticker10=arcade · independent attempts

```
runs: 5 · failed: 1 · skipped, no eligible styles: 0
within the sticker's rules: 4/5
called the catalog tool: 0/5 · exactly once: 0 · total calls: 0
model sessions: 7 · retry sessions: 2 · still failing at 5 chances: 0 · guardrail stops: 1
passes by attempt: attempt 1 → 3, attempt 3 → 1
first-pass time: median 3.01s · max 3.46s · 5 attempts
retry session time: median 1.15s · max 1.19s · 2 attempts
total time for model attempts: median 3.09s · max 5.21s · 5 attempts · sum 15.12s
time to a valid sticker: median 3.27s · max 5.21s · 4 attempts
first-pass tokens for returned picks: mean 1055 · max 1061 of 8192 (12%)
```

## Lunch with Sam

> had lunch with sam today at that little ramen place. we haven't properly caught up in like months. she said yes to the trip!! we're actually going to lisbon in march. still can't believe it.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 3/5 | passed on 3 | diecut | Sam, Lisbon | You were told you're going to lisbon in march, and it still can't be believed. | 5.21s | 0 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | sticker4 | lisbon in march | text has 15 characters (allowed 2–14) | 2.91s | 1061 | 0 |
| 1 | 2 | copy rewrite | failed | sticker4 | lunch with Sam, Lisbon trip | text has 27 characters (allowed 2–14); text has 5 words (max 3) | 1.19s | 356 | 0 |
| 1 | 3 | copy rewrite | passed | sticker4 | Sam, Lisbon |  | 1.11s | 373 | 0 |

## Back at the gym

> first time back at the gym in like six weeks. legs are jelly. i almost turned around in the car park but i went in. did the whole thing. i'm gonna be so sore tomorrow but whatever.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 1/5 | passed on 1 | diecut | legs are jelly | You walked back into the gym after six weeks, feeling weak and nearly turning around in the car park. | 3.01s | 0 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | passed | sticker4 | legs are jelly |  | 3.01s | 1054 | 0 |

## Coffee with dad

> took dad to the new cafe on the corner. he tried oat milk for the first time. he did not like it. he made a face i've never seen before. we laughed about it the whole walk home.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 1/5 | passed on 1 | diecut | oat milk face | You saw your dad make a strange face after trying oat milk, and you both laughed on the walk home. | 3.46s | 0 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | passed | sticker4 | oat milk face |  | 3.46s | 1059 | 0 |

## Grandma's recipe (bittersweet)

> i made nani's dal today. first time since she passed. i had her handwriting on the card, the little notes in the margins. it didn't taste exactly like hers but it was close. i cried a bit. it was nice though, like she was in the kitchen.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 1/5 | guardrail | — | — | May contain sensitive content | 0.35s | 0 | model guardrail |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | — | — | May contain sensitive content | 0.35s | 0 | 0 |

## Exam tomorrow

> exam tomorrow. i've done what i can i think. my brain feels full. trying to just go to bed early and not open the notes again. okay. okay. it's fine.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 1/5 | passed on 1 | diecut | it's fine | You let go of the pressure as you whispered 'it's fine' to yourself. | 3.09s | 0 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | passed | sticker4 | it's fine |  | 3.09s | 1047 | 0 |
