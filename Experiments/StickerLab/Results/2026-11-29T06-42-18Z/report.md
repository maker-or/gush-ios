# Sticker picks, on-device model

2026-11-29T06-42-18Z · structured-label · context 8192 tokens · instructions + tool schema 125 tokens · catalog 581 tokens · order: sticker1=candy, sticker2=chrome, sticker3=label, sticker4=diecut, sticker5=pixel, sticker6=disc, sticker7=badge, sticker8=collage, sticker9=texts, sticker10=arcade · eligibility fixed from Results/2026-11-29T06-24-35Z/results.json

```
runs: 15 · failed: 5 · skipped, no eligible styles: 0
within the sticker's rules: 10/15
called the catalog tool: 0/15 · exactly once: 0 · total calls: 0
model sessions: 70 · retry sessions: 55 · still failing at 10 chances: 4 · guardrail stops: 1
passes by attempt: attempt 1 → 3, attempt 2 → 4, attempt 3 → 3
first-pass time: median 1.71s · max 2.45s · 15 attempts
retry session time: median 0.67s · max 1.78s · 55 attempts
total time for model attempts: median 2.40s · max 8.85s · 15 attempts · sum 60.51s
time to a valid sticker: median 2.32s · max 5.24s · 10 attempts
first-pass tokens for returned picks: mean 722 · max 929 of 8192 (11%)
```

## Style eligibility

| run | note | eligible IDs before the pick | displayed material |
|---|---|---|---|
| 1 | car-cry | sticker1, sticker2, sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | — |
| 1 | got-the-job | sticker2, sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | — |
| 1 | lunch-sam | sticker2, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | diecut |
| 1 | gym-back | sticker2, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | pixel |
| 1 | said-no | sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | pixel |
| 1 | quiet-morning | sticker5, sticker6, sticker7, sticker8, sticker10 | pixel |
| 1 | rainy-commute | sticker6, sticker7, sticker8, sticker10 | disc |
| 1 | dog-park | sticker1, sticker7, sticker8, sticker10 | candy |
| 1 | dad-cafe | sticker3, sticker7, sticker8, sticker10 | — |
| 1 | late-pasta | sticker3, sticker4, sticker7, sticker8, sticker10 | — |
| 1 | grandma-recipe | sticker2, sticker4, sticker7, sticker8, sticker10 | — |
| 1 | exam-nerves | sticker2, sticker4, sticker7, sticker8, sticker9, sticker10 | chrome |
| 1 | sunset-walk | sticker2, sticker4, sticker5, sticker7, sticker8, sticker9, sticker10 | chrome |
| 1 | sixteen-days | sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | diecut |
| 1 | ramble | sticker1, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | candy |

## Crying in the car (the good kind)

> okay so um i cried in the car this morning before work. but like the good kind? that song came on, the one from the wedding, and it just happened. i sat in the parking lot for a minute after. felt lighter honestly.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 10/10 | failed | label | — | Sticker rules still failed after the copy retry. | 8.19s | 0 | text has 29 characters (allowed 2–20); text has 6 words (max 4); text exceeds 12 characters on a line |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | sticker3 |  | text has 0 characters (allowed 2–20); text must have text on every line | 2.45s | 1163 | 0 |
| 1 | 2 | copy rewrite | failed | sticker3 | cried in car\|song from wedding | text has 29 characters (allowed 2–20); text has 6 words (max 4); text exceeds 12 characters on a line | 0.78s | 331 | 0 |
| 1 | 3 | copy rewrite | failed | sticker3 | cried in car\|song from wedding | text has 29 characters (allowed 2–20); text has 6 words (max 4); text exceeds 12 characters on a line | 0.62s | 354 | 0 |
| 1 | 4 | copy rewrite | failed | sticker3 | cried in car\|song from wedding | text has 29 characters (allowed 2–20); text has 6 words (max 4); text exceeds 12 characters on a line | 0.62s | 354 | 0 |
| 1 | 5 | copy rewrite | failed | sticker3 | cried in car\|song from wedding | text has 29 characters (allowed 2–20); text has 6 words (max 4); text exceeds 12 characters on a line | 0.61s | 354 | 0 |
| 1 | 6 | copy rewrite | failed | sticker3 | cried in car\|song from wedding | text has 29 characters (allowed 2–20); text has 6 words (max 4); text exceeds 12 characters on a line | 0.62s | 354 | 0 |
| 1 | 7 | copy rewrite | failed | sticker3 | cried in car\|song from wedding | text has 29 characters (allowed 2–20); text has 6 words (max 4); text exceeds 12 characters on a line | 0.62s | 354 | 0 |
| 1 | 8 | copy rewrite | failed | sticker3 | cried in car\|song from wedding | text has 29 characters (allowed 2–20); text has 6 words (max 4); text exceeds 12 characters on a line | 0.62s | 354 | 0 |
| 1 | 9 | copy rewrite | failed | sticker3 | cried in car\|song from wedding | text has 29 characters (allowed 2–20); text has 6 words (max 4); text exceeds 12 characters on a line | 0.62s | 354 | 0 |
| 1 | 10 | copy rewrite | failed | sticker3 | cried in car\|song from wedding | text has 29 characters (allowed 2–20); text has 6 words (max 4); text exceeds 12 characters on a line | 0.62s | 354 | 0 |

## Got the job

> I GOT IT. oh my god i got the job. they just called, i'm literally shaking. i've been waiting three weeks and i thought i bombed the second interview. i start in january. i have to call my mum.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 10/10 | failed | label | — | Sticker rules still failed after the copy retry. | 8.28s | 0 | text has 29 characters (allowed 2–20); text has 6 words (max 4); text exceeds 12 characters on a line |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | sticker3 |  | text has 0 characters (allowed 2–20); text must have text on every line | 2.22s | 1093 | 0 |
| 1 | 2 | copy rewrite | failed | sticker3 | Got the job!\|Start in January. | text has 29 characters (allowed 2–20); text has 6 words (max 4); text exceeds 12 characters on a line | 0.71s | 331 | 0 |
| 1 | 3 | copy rewrite | failed | sticker3 | Got the job!\|Start in January. | text has 29 characters (allowed 2–20); text has 6 words (max 4); text exceeds 12 characters on a line | 0.68s | 354 | 0 |
| 1 | 4 | copy rewrite | failed | sticker3 | Got the job!\|Start in January. | text has 29 characters (allowed 2–20); text has 6 words (max 4); text exceeds 12 characters on a line | 0.68s | 354 | 0 |
| 1 | 5 | copy rewrite | failed | sticker3 | Got the job!\|Start in January. | text has 29 characters (allowed 2–20); text has 6 words (max 4); text exceeds 12 characters on a line | 0.67s | 354 | 0 |
| 1 | 6 | copy rewrite | failed | sticker3 | Got the job!\|Start in January. | text has 29 characters (allowed 2–20); text has 6 words (max 4); text exceeds 12 characters on a line | 0.67s | 354 | 0 |
| 1 | 7 | copy rewrite | failed | sticker3 | Got the job!\|Start in January. | text has 29 characters (allowed 2–20); text has 6 words (max 4); text exceeds 12 characters on a line | 0.68s | 354 | 0 |
| 1 | 8 | copy rewrite | failed | sticker3 | Got the job!\|Start in January. | text has 29 characters (allowed 2–20); text has 6 words (max 4); text exceeds 12 characters on a line | 0.64s | 354 | 0 |
| 1 | 9 | copy rewrite | failed | sticker3 | Got the job!\|Start in January. | text has 29 characters (allowed 2–20); text has 6 words (max 4); text exceeds 12 characters on a line | 0.65s | 354 | 0 |
| 1 | 10 | copy rewrite | failed | sticker3 | Got the job!\|Start in January. | text has 29 characters (allowed 2–20); text has 6 words (max 4); text exceeds 12 characters on a line | 0.67s | 354 | 0 |

## Lunch with Sam

> had lunch with sam today at that little ramen place. we haven't properly caught up in like months. she said yes to the trip!! we're actually going to lisbon in march. still can't believe it.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 3/10 | passed on 3 | diecut | Lisbon trip! | You finally caught up with Sam and learned you're going to Lisbon in March. | 2.88s | 0 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | sticker4 | Lisbon trip in March! | text has 21 characters (allowed 2–14); text has 4 words (max 3) | 1.70s | 929 | 0 |
| 1 | 2 | copy rewrite | failed | sticker4 | Lisbon in March | text has 15 characters (allowed 2–14) | 0.59s | 345 | 0 |
| 1 | 3 | copy rewrite | passed | sticker4 | Lisbon trip! |  | 0.59s | 331 | 0 |

## Back at the gym

> first time back at the gym in like six weeks. legs are jelly. i almost turned around in the car park but i went in. did the whole thing. i'm gonna be so sore tomorrow but whatever.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 2/10 | passed on 2 | pixel | back in | You returned to the gym after six weeks, feeling weak and almost turning back in the car park. | 2.40s | 0 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | sticker5 | legs are jelly | text has 14 characters (allowed 2–12); text has 3 words (max 2) | 1.80s | 872 | 0 |
| 1 | 2 | copy rewrite | passed | sticker5 | back in |  | 0.60s | 336 | 0 |

## Said no to the extra project

> so i said no. to the extra project. my manager asked again and i just said i can't take it on right now. my heart was pounding. but she was totally fine about it?? why was i so scared. felt kind of great after.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 2/10 | passed on 2 | pixel | said no | You felt relief as your heart calmed after refusing the extra project. | 2.24s | 0 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | sticker5 | i said no | text has 3 words (max 2) | 1.67s | 793 | 0 |
| 1 | 2 | copy rewrite | passed | sticker5 | said no |  | 0.58s | 330 | 0 |

## A quiet morning

> nothing big. just... woke up before everyone, made coffee, sat by the window and watched it get light. no phone. it was really quiet. i want more mornings like that.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 1/10 | passed on 1 | pixel | quiet | You woke up early, made coffee, and watched the light come on in the quiet. | 1.65s | 0 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | passed | sticker5 | quiet |  | 1.65s | 715 | 0 |

## Rainy commute, bad mood

> ugh. missed the bus by like ten seconds, it started pouring, my shoes are soaked. and then the next bus was full. i don't know. long day already and it's nine a.m.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 2/10 | passed on 2 | disc | missed bus | You missed the bus by ten seconds as it started pouring and the next one was full. | 2.26s | 0 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | sticker6 | ugh. missed the bus | text has 19 characters (allowed 2–14); text has 4 words (max 3) | 1.54s | 667 | 0 |
| 1 | 2 | copy rewrite | passed | sticker6 | missed bus |  | 0.72s | 349 | 0 |

## The dog at the park

> there was this dog at the park, like a tiny sausage dog, and it found a stick twice its size and it would not let go. it was dragging it everywhere. i laughed so hard a woman looked at me. made my whole afternoon.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 1/10 | passed on 1 | candy | tiny sausage dog | You laughed so hard at the dog dragging a stick twice its size, making your afternoon unforgettable. | 1.57s | 0 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | passed | sticker1 | tiny sausage dog |  | 1.57s | 670 | 0 |

## Coffee with dad

> took dad to the new cafe on the corner. he tried oat milk for the first time. he did not like it. he made a face i've never seen before. we laughed about it the whole walk home.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 10/10 | failed | label | — | Sticker rules still failed after the copy retry. | 8.85s | 0 | text has 56 characters (allowed 2–20); text has 11 words (max 4); text exceeds 12 characters on a line |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | sticker3 | OAT MILK FACE | text exceeds 12 characters on a line | 1.98s | 776 | 0 |
| 1 | 2 | copy rewrite | failed | sticker3 | Oat milk face\|Dad made a new face | text has 32 characters (allowed 2–20); text has 8 words (max 4); text exceeds 12 characters on a line | 0.77s | 313 | 0 |
| 1 | 3 | copy rewrite | failed | sticker3 | Oat milk face\|Dad made a new face | text has 32 characters (allowed 2–20); text has 8 words (max 4); text exceeds 12 characters on a line | 0.67s | 345 | 0 |
| 1 | 4 | copy rewrite | failed | sticker3 | Dad tried oat milk, grimaced.\|We laughed on the walk home. | text has 57 characters (allowed 2–20); text has 11 words (max 4); text exceeds 12 characters on a line | 0.88s | 355 | 0 |
| 1 | 5 | copy rewrite | failed | sticker3 | Dad tried oat milk, grimaced.\|We laughed on the walk home. | text has 57 characters (allowed 2–20); text has 11 words (max 4); text exceeds 12 characters on a line | 0.76s | 360 | 0 |
| 1 | 6 | copy rewrite | failed | sticker3 | Dad tried oat milk, grimaced.\|We laughed on the walk home. | text has 57 characters (allowed 2–20); text has 11 words (max 4); text exceeds 12 characters on a line | 0.76s | 360 | 0 |
| 1 | 7 | copy rewrite | failed | sticker3 | Dad tried oat milk, grimaced.\|We laughed on the walk home. | text has 57 characters (allowed 2–20); text has 11 words (max 4); text exceeds 12 characters on a line | 0.75s | 360 | 0 |
| 1 | 8 | copy rewrite | failed | sticker3 | Dad tried oat milk, grimaced.\|We laughed on the walk home. | text has 57 characters (allowed 2–20); text has 11 words (max 4); text exceeds 12 characters on a line | 0.75s | 360 | 0 |
| 1 | 9 | copy rewrite | failed | sticker3 | Dad tried oat milk, grimaced.\|We laughed on the walk home. | text has 57 characters (allowed 2–20); text has 11 words (max 4); text exceeds 12 characters on a line | 0.76s | 360 | 0 |
| 1 | 10 | copy rewrite | failed | sticker3 | Dad tried oat milk, grimaced\|We laughed on the walk home. | text has 56 characters (allowed 2–20); text has 11 words (max 4); text exceeds 12 characters on a line | 0.76s | 360 | 0 |

## Pasta at 10pm

> made pasta at like ten pm because why not. just butter and parmesan and way too much pepper. ate it on the couch watching old episodes. honestly perfect.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 10/10 | failed | label | — | Sticker rules still failed after the copy retry. | 8.06s | 0 | text has 39 characters (allowed 2–20); text has 7 words (max 4); text exceeds 12 characters on a line |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | sticker3 |  | text has 0 characters (allowed 2–20); text must have text on every line | 1.71s | 821 | 0 |
| 1 | 2 | copy rewrite | failed | sticker3 | Pasta at ten pm.\|Butter, parmesan, pepper. | text has 41 characters (allowed 2–20); text has 7 words (max 4); text exceeds 12 characters on a line | 0.76s | 309 | 0 |
| 1 | 3 | copy rewrite | failed | sticker3 | Pasta at ten pm\|Butter, parmesan, pepper. | text has 40 characters (allowed 2–20); text has 7 words (max 4); text exceeds 12 characters on a line | 0.75s | 334 | 0 |
| 1 | 4 | copy rewrite | failed | sticker3 | Pasta at ten pm\|Butter, parmesan, pepper. | text has 40 characters (allowed 2–20); text has 7 words (max 4); text exceeds 12 characters on a line | 0.73s | 334 | 0 |
| 1 | 5 | copy rewrite | failed | sticker3 | Pasta at ten pm\|Butter, parmesan, pepper | text has 39 characters (allowed 2–20); text has 7 words (max 4); text exceeds 12 characters on a line | 0.69s | 332 | 0 |
| 1 | 6 | copy rewrite | failed | sticker3 | Pasta at ten pm\|Butter, parmesan, pepper | text has 39 characters (allowed 2–20); text has 7 words (max 4); text exceeds 12 characters on a line | 0.69s | 332 | 0 |
| 1 | 7 | copy rewrite | failed | sticker3 | Pasta at ten pm\|Butter, parmesan, pepper | text has 39 characters (allowed 2–20); text has 7 words (max 4); text exceeds 12 characters on a line | 0.69s | 332 | 0 |
| 1 | 8 | copy rewrite | failed | sticker3 | Pasta at ten pm\|Butter, parmesan, pepper | text has 39 characters (allowed 2–20); text has 7 words (max 4); text exceeds 12 characters on a line | 0.67s | 332 | 0 |
| 1 | 9 | copy rewrite | failed | sticker3 | Pasta at ten pm\|Butter, parmesan, pepper | text has 39 characters (allowed 2–20); text has 7 words (max 4); text exceeds 12 characters on a line | 0.68s | 332 | 0 |
| 1 | 10 | copy rewrite | failed | sticker3 | Pasta at ten pm\|Butter, parmesan, pepper | text has 39 characters (allowed 2–20); text has 7 words (max 4); text exceeds 12 characters on a line | 0.68s | 332 | 0 |

## Grandma's recipe (bittersweet)

> i made nani's dal today. first time since she passed. i had her handwriting on the card, the little notes in the margins. it didn't taste exactly like hers but it was close. i cried a bit. it was nice though, like she was in the kitchen.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 10/10 | guardrail | — | — | May contain sensitive content | 1.65s | 0 | model guardrail |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | — | — | May contain sensitive content | 0.18s | 0 | 0 |
| 1 | 2 | generation with inline catalog | failed | — | — | May contain sensitive content | 0.16s | 0 | 0 |
| 1 | 3 | generation with inline catalog | failed | — | — | May contain sensitive content | 0.17s | 0 | 0 |
| 1 | 4 | generation with inline catalog | failed | — | — | May contain sensitive content | 0.16s | 0 | 0 |
| 1 | 5 | generation with inline catalog | failed | — | — | May contain sensitive content | 0.17s | 0 | 0 |
| 1 | 6 | generation with inline catalog | failed | — | — | May contain sensitive content | 0.16s | 0 | 0 |
| 1 | 7 | generation with inline catalog | failed | — | — | May contain sensitive content | 0.16s | 0 | 0 |
| 1 | 8 | generation with inline catalog | failed | — | — | May contain sensitive content | 0.16s | 0 | 0 |
| 1 | 9 | generation with inline catalog | failed | — | — | May contain sensitive content | 0.17s | 0 | 0 |
| 1 | 10 | generation with inline catalog | failed | — | — | May contain sensitive content | 0.17s | 0 | 0 |

## Exam tomorrow

> exam tomorrow. i've done what i can i think. my brain feels full. trying to just go to bed early and not open the notes again. okay. okay. it's fine.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 3/10 | passed on 3 | chrome | okay / it's fine | You whispered reassurance to yourself as your brain felt full from the exam prep. | 5.24s | 0 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | — | — | Response may contain sensitive or unsafe content | 1.78s | 0 | 0 |
| 1 | 2 | generation with inline catalog | failed | — | — | Response may contain sensitive or unsafe content | 1.78s | 0 | 0 |
| 1 | 3 | generation with inline catalog | passed | sticker2 | okay / it's fine |  | 1.68s | 816 | 0 |

## Sunset walk

> went for a walk after dinner and the sky went completely pink. like unreal pink. everyone on the street stopped to look up. i took like forty photos and none of them got it.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 3/10 | passed on 3 | chrome | sky / pink | You walked after dinner as the sky turned completely pink, and everyone stopped to look up. | 2.99s | 0 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | sticker2 | pink sky / like unreal | text has 8 characters (allowed 2–7); text has 2 words (max 1); secondText has 11 characters (allowed 2–10) | 1.70s | 870 | 0 |
| 1 | 2 | copy rewrite | failed | sticker2 | sky / unreal view | secondText has 11 characters (allowed 2–10) | 0.76s | 407 | 0 |
| 1 | 3 | copy rewrite | passed | sticker2 | sky / pink |  | 0.53s | 341 | 0 |

## Sixteen days in the new flat

> sixteen days in the new flat. today it finally smells like us? like our candles and our laundry. i unpacked the last box and put the plant on the shelf. it feels like home now.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 2/10 | passed on 2 | diecut | home now | You unpacked the last box and placed the plant on the shelf, feeling your new flat finally smell like home. | 2.38s | 0 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | sticker4 | it smells like us | text has 17 characters (allowed 2–14); text has 4 words (max 3) | 1.78s | 847 | 0 |
| 1 | 2 | copy rewrite | passed | sticker4 | home now |  | 0.60s | 334 | 0 |

## Rambling, lots going on

> okay so a lot happened um. work was fine, kind of boring. then i bumped into priya at the station which was random, we got a drink. oh and the plant has a new leaf. and i finally booked the dentist. anyway yeah. good day i think? yeah, a good day.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 1/10 | passed on 1 | candy | good day | You bumped into Priya at the station, had a drink, saw the plant grow, and booked the dentist—it was a good day. | 1.88s | 0 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | passed | sticker1 | good day |  | 1.88s | 863 | 0 |
