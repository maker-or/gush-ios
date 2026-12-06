# Sticker picks, on-device model

2026-11-29T07-03-35Z · improved · context 8192 tokens · instructions + tool schema 125 tokens · catalog 581 tokens · order: sticker1=candy, sticker2=chrome, sticker3=label, sticker4=diecut, sticker5=pixel, sticker6=disc, sticker7=badge, sticker8=collage, sticker9=texts, sticker10=arcade · independent attempts

```
runs: 15 · failed: 12 · skipped, no eligible styles: 0
within the sticker's rules: 3/15
called the catalog tool: 0/15 · exactly once: 0 · total calls: 0
model sessions: 62 · retry sessions: 47 · still failing at 5 chances: 11 · guardrail stops: 1
passes by attempt: attempt 1 → 1, attempt 2 → 1, attempt 3 → 1
first-pass time: median 3.54s · max 4.73s · 15 attempts
retry session time: median 1.24s · max 1.87s · 47 attempts
total time for model attempts: median 8.50s · max 9.84s · 15 attempts · sum 110.39s
time to a valid sticker: median 4.77s · max 5.55s · 3 attempts
first-pass tokens for returned picks: mean 1148 · max 1162 of 8192 (14%)
```

## Crying in the car (the good kind)

> okay so um i cried in the car this morning before work. but like the good kind? that song came on, the one from the wedding, and it just happened. i sat in the parking lot for a minute after. felt lighter honestly.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 5/5 | failed | label | — | Sticker rules still failed after the copy retry. | 9.28s | 0 | text has 50 characters (allowed 2–20); text has 10 words (max 4); text exceeds 12 characters on a line |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | sticker3 |  | text has 0 characters (allowed 2–20); text must have text on every line | 4.26s | 1151 | 0 |
| 1 | 2 | copy rewrite | failed | sticker3 | cried in car, song from wedding\|sat in lot, felt lighter | text has 55 characters (allowed 2–20); text has 11 words (max 4); text exceeds 12 characters on a line | 1.26s | 354 | 0 |
| 1 | 3 | copy rewrite | failed | sticker3 | cried in car, wedding song\|sat in lot, felt lighter | text has 50 characters (allowed 2–20); text has 10 words (max 4); text exceeds 12 characters on a line | 1.27s | 383 | 0 |
| 1 | 4 | copy rewrite | failed | sticker3 | cried in car, wedding song\|sat in lot, felt lighter | text has 50 characters (allowed 2–20); text has 10 words (max 4); text exceeds 12 characters on a line | 1.25s | 382 | 0 |
| 1 | 5 | copy rewrite | failed | sticker3 | cried in car, wedding song\|sat in lot, felt lighter | text has 50 characters (allowed 2–20); text has 10 words (max 4); text exceeds 12 characters on a line | 1.24s | 382 | 0 |

## Got the job

> I GOT IT. oh my god i got the job. they just called, i'm literally shaking. i've been waiting three weeks and i thought i bombed the second interview. i start in january. i have to call my mum.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 2/5 | passed on 2 | diecut | I'm in. | You are shaking with joy after finding out you got the job after waiting three weeks. | 4.77s | 0 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | sticker4 | I GOT THE JOB | text has 4 words (max 3) | 3.54s | 1145 | 0 |
| 1 | 2 | copy rewrite | passed | sticker4 | I'm in. |  | 1.23s | 363 | 0 |

## Lunch with Sam

> had lunch with sam today at that little ramen place. we haven't properly caught up in like months. she said yes to the trip!! we're actually going to lisbon in march. still can't believe it.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 5/5 | failed | label | — | Sticker rules still failed after the copy retry. | 8.82s | 0 | text has 52 characters (allowed 2–20); text has 11 words (max 4); text exceeds 12 characters on a line |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | sticker3 |  | text has 0 characters (allowed 2–20); text must have text on every line | 3.73s | 1158 | 0 |
| 1 | 2 | copy rewrite | failed | sticker3 | lunch with Sam at ramen place\|trip to Lisbon in March | text has 52 characters (allowed 2–20); text has 11 words (max 4); text exceeds 12 characters on a line | 1.26s | 345 | 0 |
| 1 | 3 | copy rewrite | failed | sticker3 | lunch with Sam at ramen place\|trip to Lisbon in March | text has 52 characters (allowed 2–20); text has 11 words (max 4); text exceeds 12 characters on a line | 1.24s | 373 | 0 |
| 1 | 4 | copy rewrite | failed | sticker3 | lunch with Sam at ramen place\|trip to Lisbon in March | text has 52 characters (allowed 2–20); text has 11 words (max 4); text exceeds 12 characters on a line | 1.29s | 373 | 0 |
| 1 | 5 | copy rewrite | failed | sticker3 | lunch with Sam at ramen place\|trip to Lisbon in March | text has 52 characters (allowed 2–20); text has 11 words (max 4); text exceeds 12 characters on a line | 1.30s | 373 | 0 |

## Back at the gym

> first time back at the gym in like six weeks. legs are jelly. i almost turned around in the car park but i went in. did the whole thing. i'm gonna be so sore tomorrow but whatever.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 5/5 | failed | label | — | Sticker rules still failed after the copy retry. | 8.95s | 0 | text has 59 characters (allowed 2–20); text has 13 words (max 4); text exceeds 12 characters on a line |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | sticker3 |  | text has 0 characters (allowed 2–20); text must have text on every line | 3.53s | 1139 | 0 |
| 1 | 2 | copy rewrite | failed | sticker3 | Back at gym in six weeks.\|Legs are jelly, did the whole thing. | text has 61 characters (allowed 2–20); text has 13 words (max 4); text exceeds 12 characters on a line | 1.51s | 352 | 0 |
| 1 | 3 | copy rewrite | failed | sticker3 | Back at gym in six weeks.\|Legs are jelly, did the whole thing. | text has 61 characters (allowed 2–20); text has 13 words (max 4); text exceeds 12 characters on a line | 1.34s | 384 | 0 |
| 1 | 4 | copy rewrite | failed | sticker3 | Back at gym in six weeks.\|Legs are jelly, did the whole thing. | text has 61 characters (allowed 2–20); text has 13 words (max 4); text exceeds 12 characters on a line | 1.26s | 384 | 0 |
| 1 | 5 | copy rewrite | failed | sticker3 | Back at gym in six weeks\|Legs are jelly, did the whole thing | text has 59 characters (allowed 2–20); text has 13 words (max 4); text exceeds 12 characters on a line | 1.32s | 382 | 0 |

## Said no to the extra project

> so i said no. to the extra project. my manager asked again and i just said i can't take it on right now. my heart was pounding. but she was totally fine about it?? why was i so scared. felt kind of great after.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 5/5 | failed | label | — | Sticker rules still failed after the copy retry. | 8.50s | 0 | text has 52 characters (allowed 2–20); text has 9 words (max 4); text exceeds 12 characters on a line |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | sticker3 |  | text has 0 characters (allowed 2–20); text must have text on every line | 3.65s | 1158 | 0 |
| 1 | 2 | copy rewrite | failed | sticker3 | said no to extra project\|manager fine, heart pounding | text has 52 characters (allowed 2–20); text has 9 words (max 4); text exceeds 12 characters on a line | 1.23s | 349 | 0 |
| 1 | 3 | copy rewrite | failed | sticker3 | said no to extra project\|manager fine, heart pounding | text has 52 characters (allowed 2–20); text has 9 words (max 4); text exceeds 12 characters on a line | 1.23s | 375 | 0 |
| 1 | 4 | copy rewrite | failed | sticker3 | said no to extra project\|manager fine, heart pounding | text has 52 characters (allowed 2–20); text has 9 words (max 4); text exceeds 12 characters on a line | 1.17s | 375 | 0 |
| 1 | 5 | copy rewrite | failed | sticker3 | said no to extra project\|manager fine, heart pounding | text has 52 characters (allowed 2–20); text has 9 words (max 4); text exceeds 12 characters on a line | 1.22s | 375 | 0 |

## A quiet morning

> nothing big. just... woke up before everyone, made coffee, sat by the window and watched it get light. no phone. it was really quiet. i want more mornings like that.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 5/5 | failed | label | — | Sticker rules still failed after the copy retry. | 8.97s | 0 | text has 48 characters (allowed 2–20); text has 9 words (max 4); text exceeds 12 characters on a line |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | sticker3 |  | text has 0 characters (allowed 2–20); text must have text on every line | 3.83s | 1141 | 0 |
| 1 | 2 | copy rewrite | failed | sticker3 | woke up early, made coffee\|sat by window, watched light | text has 54 characters (allowed 2–20); text has 10 words (max 4); text exceeds 12 characters on a line | 1.38s | 340 | 0 |
| 1 | 3 | copy rewrite | failed | sticker3 | woke up, made coffee\|sat by window, watched light | text has 48 characters (allowed 2–20); text has 9 words (max 4); text exceeds 12 characters on a line | 1.26s | 368 | 0 |
| 1 | 4 | copy rewrite | failed | sticker3 | woke up, made coffee\|sat by window, watched light | text has 48 characters (allowed 2–20); text has 9 words (max 4); text exceeds 12 characters on a line | 1.29s | 366 | 0 |
| 1 | 5 | copy rewrite | failed | sticker3 | woke up, made coffee\|sat by window, watched light | text has 48 characters (allowed 2–20); text has 9 words (max 4); text exceeds 12 characters on a line | 1.21s | 366 | 0 |

## Rainy commute, bad mood

> ugh. missed the bus by like ten seconds, it started pouring, my shoes are soaked. and then the next bus was full. i don't know. long day already and it's nine a.m.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 5/5 | failed | label | — | Sticker rules still failed after the copy retry. | 9.84s | 0 | text has 37 characters (allowed 2–20); text has 7 words (max 4); text exceeds 12 characters on a line |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | sticker3 |  | text has 0 characters (allowed 2–20); text must have text on every line | 4.73s | 1154 | 0 |
| 1 | 2 | copy rewrite | failed | sticker3 | missed bus by ten seconds\|shoes soaked, next bus full | text has 52 characters (allowed 2–20); text has 10 words (max 4); text exceeds 12 characters on a line | 1.46s | 345 | 0 |
| 1 | 3 | copy rewrite | failed | sticker3 | missed bus, shoes soaked\|next bus full | text has 37 characters (allowed 2–20); text has 7 words (max 4); text exceeds 12 characters on a line | 1.22s | 368 | 0 |
| 1 | 4 | copy rewrite | failed | sticker3 | missed bus, shoes soaked\|next bus full | text has 37 characters (allowed 2–20); text has 7 words (max 4); text exceeds 12 characters on a line | 1.28s | 364 | 0 |
| 1 | 5 | copy rewrite | failed | sticker3 | missed bus, shoes soaked\|next bus full | text has 37 characters (allowed 2–20); text has 7 words (max 4); text exceeds 12 characters on a line | 1.15s | 364 | 0 |

## The dog at the park

> there was this dog at the park, like a tiny sausage dog, and it found a stick twice its size and it would not let go. it was dragging it everywhere. i laughed so hard a woman looked at me. made my whole afternoon.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 5/5 | failed | label | — | Sticker rules still failed after the copy retry. | 9.31s | 0 | text has 53 characters (allowed 2–20); text has 10 words (max 4); text exceeds 12 characters on a line |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | sticker3 |  | text has 0 characters (allowed 2–20); text must have text on every line | 3.70s | 1153 | 0 |
| 1 | 2 | copy rewrite | failed | sticker3 | dog at park, tiny sausage\|dragged stick twice its size | text has 53 characters (allowed 2–20); text has 10 words (max 4); text exceeds 12 characters on a line | 1.30s | 350 | 0 |
| 1 | 3 | copy rewrite | failed | sticker3 | dog at park, tiny sausage\|dragged stick twice its size | text has 53 characters (allowed 2–20); text has 10 words (max 4); text exceeds 12 characters on a line | 1.25s | 379 | 0 |
| 1 | 4 | copy rewrite | failed | sticker3 | dog at park, tiny sausage\|dragged stick twice its size | text has 53 characters (allowed 2–20); text has 10 words (max 4); text exceeds 12 characters on a line | 1.18s | 379 | 0 |
| 1 | 5 | copy rewrite | failed | sticker3 | dog at park, tiny sausage\|dragged stick twice its size | text has 53 characters (allowed 2–20); text has 10 words (max 4); text exceeds 12 characters on a line | 1.87s | 379 | 0 |

## Coffee with dad

> took dad to the new cafe on the corner. he tried oat milk for the first time. he did not like it. he made a face i've never seen before. we laughed about it the whole walk home.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 5/5 | failed | label | — | Sticker rules still failed after the copy retry. | 8.36s | 0 | text has 33 characters (allowed 2–20); text has 8 words (max 4); text exceeds 12 characters on a line |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | sticker3 |  | text has 0 characters (allowed 2–20); text must have text on every line | 3.86s | 1152 | 0 |
| 1 | 2 | copy rewrite | failed | sticker3 | took dad to new cafe\|dad tried oat milk | text has 38 characters (allowed 2–20); text has 9 words (max 4); text exceeds 12 characters on a line | 1.15s | 339 | 0 |
| 1 | 3 | copy rewrite | failed | sticker3 | took dad to new cafe\|dad made face | text has 33 characters (allowed 2–20); text has 8 words (max 4); text exceeds 12 characters on a line | 1.19s | 362 | 0 |
| 1 | 4 | copy rewrite | failed | sticker3 | took dad to new cafe\|dad made face | text has 33 characters (allowed 2–20); text has 8 words (max 4); text exceeds 12 characters on a line | 1.15s | 361 | 0 |
| 1 | 5 | copy rewrite | failed | sticker3 | took dad to new cafe\|dad made face | text has 33 characters (allowed 2–20); text has 8 words (max 4); text exceeds 12 characters on a line | 1.01s | 361 | 0 |

## Pasta at 10pm

> made pasta at like ten pm because why not. just butter and parmesan and way too much pepper. ate it on the couch watching old episodes. honestly perfect.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 3/5 | passed on 3 | label | made\|ate on couch | You made pasta at ten pm with butter and parmesan and too much pepper, eating it on the couch while watching old episodes. | 5.55s | 0 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | sticker3 |  | text has 0 characters (allowed 2–20); text must have text on every line | 3.54s | 1139 | 0 |
| 1 | 2 | copy rewrite | failed | sticker3 | made pasta late\|ate on couch | text has 27 characters (allowed 2–20); text has 6 words (max 4); text exceeds 12 characters on a line | 1.15s | 330 | 0 |
| 1 | 3 | copy rewrite | passed | sticker3 | made\|ate on couch |  | 0.86s | 332 | 0 |

## Grandma's recipe (bittersweet)

> i made nani's dal today. first time since she passed. i had her handwriting on the card, the little notes in the margins. it didn't taste exactly like hers but it was close. i cried a bit. it was nice though, like she was in the kitchen.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 1/5 | guardrail | — | — | May contain sensitive content | 0.31s | 0 | model guardrail |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | — | — | May contain sensitive content | 0.31s | 0 | 0 |

## Exam tomorrow

> exam tomorrow. i've done what i can i think. my brain feels full. trying to just go to bed early and not open the notes again. okay. okay. it's fine.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 5/5 | failed | label | — | Sticker rules still failed after the copy retry. | 7.99s | 0 | text has 43 characters (allowed 2–20); text has 7 words (max 4); text exceeds 12 characters on a line |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | sticker3 |  | text has 0 characters (allowed 2–20); text must have text on every line | 3.23s | 1140 | 0 |
| 1 | 2 | copy rewrite | failed | sticker3 | exam tomorrow\|brain full, sleep early | text has 36 characters (allowed 2–20); text has 6 words (max 4); text exceeds 12 characters on a line | 1.34s | 341 | 0 |
| 1 | 3 | copy rewrite | failed | sticker3 | exam tomorrow, brain full\|sleep early, okay. | text has 43 characters (allowed 2–20); text has 7 words (max 4); text exceeds 12 characters on a line | 1.25s | 360 | 0 |
| 1 | 4 | copy rewrite | failed | sticker3 | exam tomorrow, brain full\|sleep early, okay. | text has 43 characters (allowed 2–20); text has 7 words (max 4); text exceeds 12 characters on a line | 1.13s | 362 | 0 |
| 1 | 5 | copy rewrite | failed | sticker3 | exam tomorrow, brain full\|sleep early, okay. | text has 43 characters (allowed 2–20); text has 7 words (max 4); text exceeds 12 characters on a line | 1.05s | 362 | 0 |

## Sunset walk

> went for a walk after dinner and the sky went completely pink. like unreal pink. everyone on the street stopped to look up. i took like forty photos and none of them got it.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 5/5 | failed | label | — | Sticker rules still failed after the copy retry. | 8.51s | 0 | text has 51 characters (allowed 2–20); text has 9 words (max 4); text exceeds 12 characters on a line |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | sticker3 |  | text has 0 characters (allowed 2–20); text must have text on every line | 3.54s | 1135 | 0 |
| 1 | 2 | copy rewrite | failed | sticker3 | walked after dinner, sky pink.\|photos missed the moment. | text has 55 characters (allowed 2–20); text has 9 words (max 4); text exceeds 12 characters on a line | 1.40s | 338 | 0 |
| 1 | 3 | copy rewrite | failed | sticker3 | walk after dinner, sky pink\|photos missed the moment | text has 51 characters (allowed 2–20); text has 9 words (max 4); text exceeds 12 characters on a line | 1.20s | 361 | 0 |
| 1 | 4 | copy rewrite | failed | sticker3 | walk after dinner, sky pink\|photos missed the moment | text has 51 characters (allowed 2–20); text has 9 words (max 4); text exceeds 12 characters on a line | 1.18s | 360 | 0 |
| 1 | 5 | copy rewrite | failed | sticker3 | walk after dinner, sky pink\|photos missed the moment | text has 51 characters (allowed 2–20); text has 9 words (max 4); text exceeds 12 characters on a line | 1.19s | 360 | 0 |

## Sixteen days in the new flat

> sixteen days in the new flat. today it finally smells like us? like our candles and our laundry. i unpacked the last box and put the plant on the shelf. it feels like home now.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 5/5 | failed | label | — | Sticker rules still failed after the copy retry. | 7.92s | 0 | text has 61 characters (allowed 2–20); text has 10 words (max 4); text exceeds 12 characters on a line |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | sticker3 |  | text has 0 characters (allowed 2–20); text must have text on every line | 3.10s | 1144 | 0 |
| 1 | 2 | copy rewrite | failed | sticker3 | sixteen days. smells like us.\|candles, laundry, plant on shelf. | text has 62 characters (allowed 2–20); text has 10 words (max 4); text exceeds 12 characters on a line | 1.20s | 347 | 0 |
| 1 | 3 | copy rewrite | failed | sticker3 | sixteen days. smells like us\|candles, laundry, plant on shelf. | text has 61 characters (allowed 2–20); text has 10 words (max 4); text exceeds 12 characters on a line | 1.13s | 378 | 0 |
| 1 | 4 | copy rewrite | failed | sticker3 | sixteen days. smells like us\|candles, laundry, plant on shelf. | text has 61 characters (allowed 2–20); text has 10 words (max 4); text exceeds 12 characters on a line | 1.35s | 378 | 0 |
| 1 | 5 | copy rewrite | failed | sticker3 | sixteen days. smells like us\|candles, laundry, plant on shelf. | text has 61 characters (allowed 2–20); text has 10 words (max 4); text exceeds 12 characters on a line | 1.14s | 378 | 0 |

## Rambling, lots going on

> okay so a lot happened um. work was fine, kind of boring. then i bumped into priya at the station which was random, we got a drink. oh and the plant has a new leaf. and i finally booked the dentist. anyway yeah. good day i think? yeah, a good day.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 1/5 | passed on 1 | diecut | a good day | You finally booked the dentist after a random encounter with Priya at the station. | 3.31s | 0 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | passed | sticker4 | a good day |  | 3.31s | 1162 | 0 |
