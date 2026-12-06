# Sticker picks, on-device model

2026-11-29T07-30-17Z · improved · context 8192 tokens · instructions + tool schema 125 tokens · catalog 580 tokens · order: sticker1=candy, sticker2=chrome, sticker3=label, sticker4=diecut, sticker5=pixel, sticker6=disc, sticker7=badge, sticker8=collage, sticker9=texts, sticker10=arcade · independent attempts

```
runs: 5 · failed: 2 · skipped, no eligible styles: 0
within the sticker's rules: 3/5
called the catalog tool: 0/5 · exactly once: 0 · total calls: 0
model sessions: 9 · retry sessions: 4 · still failing at 5 chances: 1 · guardrail stops: 1
passes by attempt: attempt 1 → 3
first-pass time: median 3.12s · max 3.18s · 5 attempts
retry session time: median 1.17s · max 1.52s · 4 attempts
total time for model attempts: median 3.14s · max 7.69s · 5 attempts · sum 17.50s
time to a valid sticker: median 3.14s · max 3.18s · 3 attempts
first-pass tokens for returned picks: mean 1054 · max 1064 of 8192 (12%)
```

## Lunch with Sam

> had lunch with sam today at that little ramen place. we haven't properly caught up in like months. she said yes to the trip!! we're actually going to lisbon in march. still can't believe it.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 5/5 | failed | label | — | Sticker rules still failed after the copy retry. | 7.69s | 0 | text has 22 characters (allowed 2–20); text exceeds 12 characters on a line |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | sticker3 | lisbon in march | text exceeds 12 characters on a line | 2.76s | 1057 | 0 |
| 1 | 2 | copy rewrite | failed | sticker3 | lunch with Sam \|   Lisbon trip in March | text has 38 characters (allowed 2–20); text has 7 words (max 4); text must use \| for line breaks where allowed; text exceeds 12 characters on a line | 1.52s | 383 | 0 |
| 1 | 3 | copy rewrite | failed | sticker3 | lunch with Sam \| Lisbon trip | text has 27 characters (allowed 2–20); text has 5 words (max 4); text exceeds 12 characters on a line | 1.07s | 423 | 0 |
| 1 | 4 | copy rewrite | failed | sticker3 | lunch with Sam \| Lisbon | text has 22 characters (allowed 2–20); text exceeds 12 characters on a line | 1.15s | 407 | 0 |
| 1 | 5 | copy rewrite | failed | sticker3 | lunch with Sam \| Lisbon | text has 22 characters (allowed 2–20); text exceeds 12 characters on a line | 1.20s | 389 | 0 |

## Back at the gym

> first time back at the gym in like six weeks. legs are jelly. i almost turned around in the car park but i went in. did the whole thing. i'm gonna be so sore tomorrow but whatever.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 1/5 | passed on 1 | diecut | legs are jelly | You went back to the gym after six weeks, even though your legs were jelly and you almost turned around in the car park. | 3.14s | 0 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | passed | sticker4 | legs are jelly |  | 3.14s | 1064 | 0 |

## Coffee with dad

> took dad to the new cafe on the corner. he tried oat milk for the first time. he did not like it. he made a face i've never seen before. we laughed about it the whole walk home.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 1/5 | passed on 1 | diecut | oat milk face | You saw your dad make a strange face after trying oat milk at the new cafe. | 3.18s | 0 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | passed | sticker4 | oat milk face |  | 3.18s | 1049 | 0 |

## Grandma's recipe (bittersweet)

> i made nani's dal today. first time since she passed. i had her handwriting on the card, the little notes in the margins. it didn't taste exactly like hers but it was close. i cried a bit. it was nice though, like she was in the kitchen.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 1/5 | guardrail | — | — | May contain sensitive content | 0.37s | 0 | model guardrail |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | — | — | May contain sensitive content | 0.37s | 0 | 0 |

## Exam tomorrow

> exam tomorrow. i've done what i can i think. my brain feels full. trying to just go to bed early and not open the notes again. okay. okay. it's fine.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 1/5 | passed on 1 | diecut | it's fine | You whispered 'it's fine' as your brain felt full and you tried to rest. | 3.12s | 0 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | passed | sticker4 | it's fine |  | 3.12s | 1049 | 0 |
