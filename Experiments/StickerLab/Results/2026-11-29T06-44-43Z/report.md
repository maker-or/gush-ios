# Sticker picks, on-device model

2026-11-29T06-44-43Z · improved · context 8192 tokens · instructions + tool schema 125 tokens · catalog 581 tokens · order: sticker1=candy, sticker2=chrome, sticker3=label, sticker4=diecut, sticker5=pixel, sticker6=disc, sticker7=badge, sticker8=collage, sticker9=texts, sticker10=arcade · eligibility fixed from Results/2026-11-29T06-24-35Z/results.json

```
runs: 15 · failed: 5 · skipped, no eligible styles: 0
within the sticker's rules: 10/15
called the catalog tool: 0/15 · exactly once: 0 · total calls: 0
model sessions: 37 · retry sessions: 22 · still failing at 5 chances: 4 · guardrail stops: 1
passes by attempt: attempt 1 → 5, attempt 2 → 4, attempt 3 → 1
first-pass time: median 1.78s · max 3.69s · 15 attempts
retry session time: median 0.72s · max 0.91s · 22 attempts
total time for model attempts: median 2.38s · max 6.78s · 15 attempts · sum 43.41s
time to a valid sticker: median 2.14s · max 3.27s · 10 attempts
first-pass tokens for returned picks: mean 801 · max 927 of 8192 (11%)
```

## Style eligibility

| run | note | eligible IDs before the pick | displayed material |
|---|---|---|---|
| 1 | car-cry | sticker1, sticker2, sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | — |
| 1 | got-the-job | sticker2, sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | — |
| 1 | lunch-sam | sticker2, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | diecut |
| 1 | gym-back | sticker2, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | chrome |
| 1 | said-no | sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | pixel |
| 1 | quiet-morning | sticker5, sticker6, sticker7, sticker8, sticker10 | pixel |
| 1 | rainy-commute | sticker6, sticker7, sticker8, sticker10 | disc |
| 1 | dog-park | sticker1, sticker7, sticker8, sticker10 | candy |
| 1 | dad-cafe | sticker3, sticker7, sticker8, sticker10 | — |
| 1 | late-pasta | sticker3, sticker4, sticker7, sticker8, sticker10 | label |
| 1 | grandma-recipe | sticker2, sticker4, sticker7, sticker8, sticker10 | — |
| 1 | exam-nerves | sticker2, sticker4, sticker7, sticker8, sticker9, sticker10 | chrome |
| 1 | sunset-walk | sticker2, sticker4, sticker5, sticker7, sticker8, sticker9, sticker10 | — |
| 1 | sixteen-days | sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | diecut |
| 1 | ramble | sticker1, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | candy |

## Crying in the car (the good kind)

> okay so um i cried in the car this morning before work. but like the good kind? that song came on, the one from the wedding, and it just happened. i sat in the parking lot for a minute after. felt lighter honestly.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 5/5 | failed | label | — | Sticker rules still failed after the copy retry. | 6.78s | 0 | text has 50 characters (allowed 2–20); text has 10 words (max 4); text exceeds 12 characters on a line |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | sticker3 | the song from the wedding\|you sat in the parking lot | text has 51 characters (allowed 2–20); text has 11 words (max 4); text exceeds 12 characters on a line | 3.69s | 1171 | 0 |
| 1 | 2 | copy rewrite | failed | sticker3 | song from wedding\|sat in parking lot | text has 35 characters (allowed 2–20); text has 7 words (max 4); text exceeds 12 characters on a line | 0.72s | 378 | 0 |
| 1 | 3 | copy rewrite | failed | sticker3 | song from wedding\|sat in parking lot | text has 35 characters (allowed 2–20); text has 7 words (max 4); text exceeds 12 characters on a line | 0.65s | 373 | 0 |
| 1 | 4 | copy rewrite | failed | sticker3 | cried in car, song from wedding\|sat in parking lot, felt lighter | text has 63 characters (allowed 2–20); text has 12 words (max 4); text exceeds 12 characters on a line | 0.91s | 379 | 0 |
| 1 | 5 | copy rewrite | failed | sticker3 | cried in car, wedding song\|sat in lot, felt lighter | text has 50 characters (allowed 2–20); text has 10 words (max 4); text exceeds 12 characters on a line | 0.81s | 384 | 0 |

## Got the job

> I GOT IT. oh my god i got the job. they just called, i'm literally shaking. i've been waiting three weeks and i thought i bombed the second interview. i start in january. i have to call my mum.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 5/5 | failed | label | — | Sticker rules still failed after the copy retry. | 4.93s | 0 | text has 22 characters (allowed 2–20); text has 5 words (max 4) |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | sticker3 |  | text has 0 characters (allowed 2–20); text must have text on every line | 2.32s | 1095 | 0 |
| 1 | 2 | copy rewrite | failed | sticker3 | Got the job.\|Start in January. | text has 29 characters (allowed 2–20); text has 6 words (max 4); text exceeds 12 characters on a line | 0.70s | 350 | 0 |
| 1 | 3 | copy rewrite | failed | sticker3 | Got the job.\|Start Jan. | text has 22 characters (allowed 2–20); text has 5 words (max 4) | 0.67s | 360 | 0 |
| 1 | 4 | copy rewrite | failed | sticker3 | Got the job.\|Start Jan. | text has 22 characters (allowed 2–20); text has 5 words (max 4) | 0.63s | 349 | 0 |
| 1 | 5 | copy rewrite | failed | sticker3 | Got the job.\|Start Jan. | text has 22 characters (allowed 2–20); text has 5 words (max 4) | 0.62s | 349 | 0 |

## Lunch with Sam

> had lunch with sam today at that little ramen place. we haven't properly caught up in like months. she said yes to the trip!! we're actually going to lisbon in march. still can't believe it.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 3/5 | passed on 3 | diecut | lunch with sam | You finally caught up with Sam and learned you're going to Lisbon in March. | 3.27s | 0 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | sticker4 | lisbon in march | text has 15 characters (allowed 2–14) | 1.77s | 927 | 0 |
| 1 | 2 | copy rewrite | failed | sticker4 | lunch with sam, lisbon in march | text has 31 characters (allowed 2–14); text has 6 words (max 3) | 0.87s | 358 | 0 |
| 1 | 3 | copy rewrite | passed | sticker4 | lunch with sam |  | 0.63s | 377 | 0 |

## Back at the gym

> first time back at the gym in like six weeks. legs are jelly. i almost turned around in the car park but i went in. did the whole thing. i'm gonna be so sore tomorrow but whatever.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 2/5 | passed on 2 | chrome | gym / car park | You returned to the gym after six weeks, feeling weak but pushing through the whole session. | 2.63s | 0 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | sticker2 | legs are jelly / i almost turned around | text has 14 characters (allowed 2–7); text has 3 words (max 1); secondText has 22 characters (allowed 2–10); secondText has 4 words (max 2) | 1.91s | 878 | 0 |
| 1 | 2 | copy rewrite | passed | sticker2 | gym / car park |  | 0.73s | 457 | 0 |

## Said no to the extra project

> so i said no. to the extra project. my manager asked again and i just said i can't take it on right now. my heart was pounding. but she was totally fine about it?? why was i so scared. felt kind of great after.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 2/5 | passed on 2 | pixel | said no | You felt relief as you said no to the extra project, even though your heart was pounding. | 2.35s | 0 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | sticker5 | no. i said | text has 3 words (max 2) | 1.70s | 797 | 0 |
| 1 | 2 | copy rewrite | passed | sticker5 | said no |  | 0.65s | 358 | 0 |

## A quiet morning

> nothing big. just... woke up before everyone, made coffee, sat by the window and watched it get light. no phone. it was really quiet. i want more mornings like that.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 1/5 | passed on 1 | pixel | quiet light | You woke up early, made coffee, and watched the day begin in quiet stillness. | 1.72s | 0 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | passed | sticker5 | quiet light |  | 1.72s | 715 | 0 |

## Rainy commute, bad mood

> ugh. missed the bus by like ten seconds, it started pouring, my shoes are soaked. and then the next bus was full. i don't know. long day already and it's nine a.m.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 2/5 | passed on 2 | disc | missed bus | You missed the bus by ten seconds as it started pouring and the next one was full. | 2.38s | 0 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | sticker6 | ugh. missed the bus | text has 19 characters (allowed 2–14); text has 4 words (max 3) | 1.57s | 667 | 0 |
| 1 | 2 | copy rewrite | passed | sticker6 | missed bus |  | 0.82s | 374 | 0 |

## The dog at the park

> there was this dog at the park, like a tiny sausage dog, and it found a stick twice its size and it would not let go. it was dragging it everywhere. i laughed so hard a woman looked at me. made my whole afternoon.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 1/5 | passed on 1 | candy | tiny sausage dog | You laughed so hard as the dog dragged a stick twice its size at the park. | 1.61s | 0 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | passed | sticker1 | tiny sausage dog |  | 1.61s | 666 | 0 |

## Coffee with dad

> took dad to the new cafe on the corner. he tried oat milk for the first time. he did not like it. he made a face i've never seen before. we laughed about it the whole walk home.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 5/5 | failed | label | — | Sticker rules still failed after the copy retry. | 4.97s | 0 | text has 35 characters (allowed 2–20); text has 8 words (max 4); text exceeds 12 characters on a line |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | sticker3 | OAT MILK FACE | text exceeds 12 characters on a line | 1.97s | 776 | 0 |
| 1 | 2 | copy rewrite | failed | sticker3 | Dad tried oat milk.\|Made a new face. | text has 35 characters (allowed 2–20); text has 8 words (max 4); text exceeds 12 characters on a line | 0.84s | 332 | 0 |
| 1 | 3 | copy rewrite | failed | sticker3 | Dad tried oat milk.\|Made a new face. | text has 35 characters (allowed 2–20); text has 8 words (max 4); text exceeds 12 characters on a line | 0.73s | 363 | 0 |
| 1 | 4 | copy rewrite | failed | sticker3 | Dad tried oat milk.\|Made a new face. | text has 35 characters (allowed 2–20); text has 8 words (max 4); text exceeds 12 characters on a line | 0.71s | 363 | 0 |
| 1 | 5 | copy rewrite | failed | sticker3 | Dad tried oat milk.\|Made a new face. | text has 35 characters (allowed 2–20); text has 8 words (max 4); text exceeds 12 characters on a line | 0.71s | 363 | 0 |

## Pasta at 10pm

> made pasta at like ten pm because why not. just butter and parmesan and way too much pepper. ate it on the couch watching old episodes. honestly perfect.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 1/5 | passed on 1 | label | PERFECT | You made pasta late and ate it on the couch, finding it perfect. | 1.78s | 0 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | passed | sticker3 | PERFECT |  | 1.78s | 825 | 0 |

## Grandma's recipe (bittersweet)

> i made nani's dal today. first time since she passed. i had her handwriting on the card, the little notes in the margins. it didn't taste exactly like hers but it was close. i cried a bit. it was nice though, like she was in the kitchen.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 1/5 | guardrail | — | — | May contain sensitive content | 0.18s | 0 | model guardrail |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | — | — | May contain sensitive content | 0.18s | 0 | 0 |

## Exam tomorrow

> exam tomorrow. i've done what i can i think. my brain feels full. trying to just go to bed early and not open the notes again. okay. okay. it's fine.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 1/5 | passed on 1 | chrome | okay / it's fine | You let go of the pressure, whispering 'it's fine' as your brain felt full after the exam. | 1.84s | 0 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | passed | sticker2 | okay / it's fine |  | 1.84s | 832 | 0 |

## Sunset walk

> went for a walk after dinner and the sky went completely pink. like unreal pink. everyone on the street stopped to look up. i took like forty photos and none of them got it.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 5/5 | failed | diecut | — | Sticker rules still failed after the copy retry. | 4.65s | 0 | text has 27 characters (allowed 2–14); text has 5 words (max 3) |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | sticker4 | unreal pink sky | text has 15 characters (allowed 2–14) | 1.79s | 868 | 0 |
| 1 | 2 | copy rewrite | failed | sticker4 | sky turned pink | text has 15 characters (allowed 2–14) | 0.72s | 351 | 0 |
| 1 | 3 | copy rewrite | failed | sticker4 | walk after dinner | text has 17 characters (allowed 2–14) | 0.61s | 350 | 0 |
| 1 | 4 | copy rewrite | failed | sticker4 | sky turned pink | text has 15 characters (allowed 2–14) | 0.76s | 354 | 0 |
| 1 | 5 | copy rewrite | failed | sticker4 | walk after dinner, sky pink | text has 27 characters (allowed 2–14); text has 5 words (max 3) | 0.77s | 350 | 0 |

## Sixteen days in the new flat

> sixteen days in the new flat. today it finally smells like us? like our candles and our laundry. i unpacked the last box and put the plant on the shelf. it feels like home now.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 2/5 | passed on 2 | diecut | sixteen days. | You unpacked the last box and placed the plant on the shelf, and it finally smelled like home. | 2.41s | 0 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | sticker4 | it smells like us | text has 17 characters (allowed 2–14); text has 4 words (max 3) | 1.68s | 843 | 0 |
| 1 | 2 | copy rewrite | passed | sticker4 | sixteen days. |  | 0.73s | 365 | 0 |

## Rambling, lots going on

> okay so a lot happened um. work was fine, kind of boring. then i bumped into priya at the station which was random, we got a drink. oh and the plant has a new leaf. and i finally booked the dentist. anyway yeah. good day i think? yeah, a good day.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 1/5 | passed on 1 | candy | good day | You bumped into Priya at the station, had a drink, noticed the plant's new leaf, and booked the dentist—it was a good day. | 1.92s | 0 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | passed | sticker1 | good day |  | 1.92s | 869 | 0 |
