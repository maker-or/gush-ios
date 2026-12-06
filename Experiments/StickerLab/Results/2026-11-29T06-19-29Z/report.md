# Sticker picks, on-device model

2026-11-29T06-19-29Z · context 8192 tokens · instructions + tool schema 259 tokens · catalog 580 tokens · order: sticker1=candy, sticker2=chrome, sticker3=label, sticker4=diecut, sticker5=pixel, sticker6=disc, sticker7=badge, sticker8=collage, sticker9=texts, sticker10=arcade · rolling seven-day history, 1 attempts per simulated day

```
runs: 15 · failed: 5 · skipped, no eligible styles: 0
within the sticker's rules: 10/15
called the catalog tool: 13/15 · exactly once: 0 · total calls: 39
model sessions: 76 · retry sessions: 61 · still failing at 10 chances: 5
passes by attempt: attempt 2 → 5, attempt 3 → 4, attempt 4 → 1
first-pass time: median 3.25s · max 7.35s · 15 attempts
retry session time: median 0.84s · max 3.32s · 61 attempts
total time for model attempts: median 5.58s · max 20.42s · 15 attempts · sum 121.05s
first-pass tokens for returned picks: mean 0 · max 0 of 8192 (0%)
```

## Daily style availability

| day | note | eligible IDs before the pick | displayed material |
|---|---|---|---|
| 1 | car-cry | sticker1, sticker2, sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | candy |
| 2 | got-the-job | sticker2, sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | chrome |
| 3 | lunch-sam | sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | — |
| 4 | gym-back | sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | — |
| 5 | said-no | sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | — |
| 6 | quiet-morning | sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | label |
| 7 | rainy-commute | sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | diecut |
| 8 | dog-park | sticker1, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | candy |
| 9 | dad-cafe | sticker2, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | pixel |
| 10 | late-pasta | sticker2, sticker6, sticker7, sticker8, sticker9, sticker10 | chrome |
| 11 | grandma-recipe | sticker6, sticker7, sticker8, sticker9, sticker10 | — |
| 12 | exam-nerves | sticker6, sticker7, sticker8, sticker9, sticker10 | — |
| 13 | sunset-walk | sticker3, sticker6, sticker7, sticker8, sticker9, sticker10 | label |
| 14 | sixteen-days | sticker4, sticker6, sticker7, sticker8, sticker9, sticker10 | diecut |
| 15 | ramble | sticker1, sticker6, sticker7, sticker8, sticker9, sticker10 | candy |

## Crying in the car (the good kind)

> okay so um i cried in the car this morning before work. but like the good kind? that song came on, the one from the wedding, and it just happened. i sat in the parking lot for a minute after. felt lighter honestly.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 2/10 | passed on 2 | candy | the good kind | You sat in the parking lot feeling lighter after crying to the wedding song. | 9.04s | 3 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation | failed | — | — | The model repeatedly requested the sticker catalog. | 5.72s | 0 | 3 |
| 1 | 2 | generation with inline catalog | passed | sticker1 | the good kind |  | 3.32s | 1058 | 0 |

## Got the job

> I GOT IT. oh my god i got the job. they just called, i'm literally shaking. i've been waiting three weeks and i thought i bombed the second interview. i start in january. i have to call my mum.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 4/10 | passed on 4 | chrome | january / mum | You are shaking with joy after finding out you got the job after three weeks of waiting. | 12.05s | 3 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation | failed | — | — | The model repeatedly requested the sticker catalog. | 7.35s | 0 | 3 |
| 1 | 2 | generation with inline catalog | failed | sticker2 | GOT IT / i got the job | text has 2 words (max 1); text should be lowercase; secondText has 13 characters (allowed 2–10); secondText has 4 words (max 2) | 3.20s | 1010 | 0 |
| 1 | 3 | copy rewrite | failed | sticker2 | january / start january | secondText has 13 characters (allowed 2–10) | 0.82s | 425 | 0 |
| 1 | 4 | copy rewrite | passed | sticker2 | january / mum |  | 0.68s | 355 | 0 |

## Lunch with Sam

> had lunch with sam today at that little ramen place. we haven't properly caught up in like months. she said yes to the trip!! we're actually going to lisbon in march. still can't believe it.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 10/10 | failed | label | — | Sticker rules still failed after the copy retry. | 20.42s | 3 | text must have text on every line; text exceeds 12 characters on a line |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation | failed | — | — | The model repeatedly requested the sticker catalog. | 6.23s | 0 | 3 |
| 1 | 2 | generation with inline catalog | failed | sticker3 | Lisbon in March! | text exceeds 12 characters on a line | 3.32s | 913 | 0 |
| 1 | 3 | copy rewrite | failed | sticker3 | Lisbon trip \| | text must have text on every line | 1.35s | 348 | 0 |
| 1 | 4 | copy rewrite | failed | sticker3 | lunch with sam \| | text must have text on every line; text exceeds 12 characters on a line | 1.42s | 356 | 0 |
| 1 | 5 | copy rewrite | failed | sticker3 | lunch with sam \| | text must have text on every line; text exceeds 12 characters on a line | 1.52s | 360 | 0 |
| 1 | 6 | copy rewrite | failed | sticker3 | lunch with sam \| | text must have text on every line; text exceeds 12 characters on a line | 1.49s | 360 | 0 |
| 1 | 7 | copy rewrite | failed | sticker3 | lunch with sam \| | text must have text on every line; text exceeds 12 characters on a line | 1.52s | 360 | 0 |
| 1 | 8 | copy rewrite | failed | sticker3 | lunch with sam \| | text must have text on every line; text exceeds 12 characters on a line | 1.13s | 356 | 0 |
| 1 | 9 | copy rewrite | failed | sticker3 | lunch with sam \| | text must have text on every line; text exceeds 12 characters on a line | 1.45s | 360 | 0 |
| 1 | 10 | copy rewrite | failed | sticker3 | lunch with sam \| | text must have text on every line; text exceeds 12 characters on a line | 0.99s | 356 | 0 |

## Back at the gym

> first time back at the gym in like six weeks. legs are jelly. i almost turned around in the car park but i went in. did the whole thing. i'm gonna be so sore tomorrow but whatever.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 10/10 | failed | label | — | Sticker rules still failed after the copy retry. | 15.57s | 3 | text has 23 characters (allowed 2–20); text has 5 words (max 4) |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation | failed | — | — | The model repeatedly requested the sticker catalog. | 4.73s | 0 | 3 |
| 1 | 2 | generation with inline catalog | failed | sticker3 | back in the gym after six weeks \| legs are jelly | text has 47 characters (allowed 2–20); text has 10 words (max 4); text exceeds 12 characters on a line | 2.95s | 926 | 0 |
| 1 | 3 | copy rewrite | failed | sticker3 | first back \| legs jelly | text has 22 characters (allowed 2–20) | 1.17s | 381 | 0 |
| 1 | 4 | copy rewrite | failed | sticker3 | Back at gym \| legs jelly | text has 23 characters (allowed 2–20); text has 5 words (max 4) | 1.00s | 355 | 0 |
| 1 | 5 | copy rewrite | failed | sticker3 | Back at gym \| legs jelly | text has 23 characters (allowed 2–20); text has 5 words (max 4) | 1.02s | 367 | 0 |
| 1 | 6 | copy rewrite | failed | sticker3 | Back at gym \| legs jelly | text has 23 characters (allowed 2–20); text has 5 words (max 4) | 0.96s | 367 | 0 |
| 1 | 7 | copy rewrite | failed | sticker3 | Back at gym \| legs jelly | text has 23 characters (allowed 2–20); text has 5 words (max 4) | 0.95s | 367 | 0 |
| 1 | 8 | copy rewrite | failed | sticker3 | Back at gym \| legs jelly | text has 23 characters (allowed 2–20); text has 5 words (max 4) | 0.93s | 367 | 0 |
| 1 | 9 | copy rewrite | failed | sticker3 | Back at gym \| legs jelly | text has 23 characters (allowed 2–20); text has 5 words (max 4) | 0.93s | 367 | 0 |
| 1 | 10 | copy rewrite | failed | sticker3 | Back at gym \| legs jelly | text has 23 characters (allowed 2–20); text has 5 words (max 4) | 0.92s | 367 | 0 |

## Said no to the extra project

> so i said no. to the extra project. my manager asked again and i just said i can't take it on right now. my heart was pounding. but she was totally fine about it?? why was i so scared. felt kind of great after.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 10/10 | failed | label | — | Sticker rules still failed after the copy retry. | 12.70s | 3 | text has 23 characters (allowed 2–20); text exceeds 12 characters on a line |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation | failed | — | — | The model repeatedly requested the sticker catalog. | 3.74s | 0 | 3 |
| 1 | 2 | generation with inline catalog | failed | sticker3 | i said no \| felt great | text has 21 characters (allowed 2–20); text has 5 words (max 4) | 2.46s | 925 | 0 |
| 1 | 3 | copy rewrite | failed | sticker3 | said no \| heart pounding | text has 23 characters (allowed 2–20); text exceeds 12 characters on a line | 0.93s | 374 | 0 |
| 1 | 4 | copy rewrite | failed | sticker3 | said no \| heart pounding | text has 23 characters (allowed 2–20); text exceeds 12 characters on a line | 0.84s | 372 | 0 |
| 1 | 5 | copy rewrite | failed | sticker3 | said no \| heart pounding | text has 23 characters (allowed 2–20); text exceeds 12 characters on a line | 0.80s | 372 | 0 |
| 1 | 6 | copy rewrite | failed | sticker3 | said no \| heart pounding | text has 23 characters (allowed 2–20); text exceeds 12 characters on a line | 0.79s | 372 | 0 |
| 1 | 7 | copy rewrite | failed | sticker3 | said no \| heart pounding | text has 23 characters (allowed 2–20); text exceeds 12 characters on a line | 0.81s | 372 | 0 |
| 1 | 8 | copy rewrite | failed | sticker3 | said no \| heart pounding | text has 23 characters (allowed 2–20); text exceeds 12 characters on a line | 0.78s | 372 | 0 |
| 1 | 9 | copy rewrite | failed | sticker3 | said no \| heart pounding | text has 23 characters (allowed 2–20); text exceeds 12 characters on a line | 0.78s | 372 | 0 |
| 1 | 10 | copy rewrite | failed | sticker3 | said no \| heart pounding | text has 23 characters (allowed 2–20); text exceeds 12 characters on a line | 0.77s | 372 | 0 |

## A quiet morning

> nothing big. just... woke up before everyone, made coffee, sat by the window and watched it get light. no phone. it was really quiet. i want more mornings like that.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 2/10 | passed on 2 | label | quiet \| light | You woke up early, made coffee, and watched the world slowly brighten without any distractions. | 5.53s | 3 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation | failed | — | — | The model repeatedly requested the sticker catalog. | 3.28s | 0 | 3 |
| 1 | 2 | generation with inline catalog | passed | sticker3 | quiet \| light |  | 2.25s | 906 | 0 |

## Rainy commute, bad mood

> ugh. missed the bus by like ten seconds, it started pouring, my shoes are soaked. and then the next bus was full. i don't know. long day already and it's nine a.m.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 3/10 | passed on 3 | diecut | late again | You missed the bus by ten seconds as it started pouring and the next one was full. | 5.58s | 3 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation | failed | — | — | The model repeatedly requested the sticker catalog. | 2.94s | 0 | 3 |
| 1 | 2 | generation with inline catalog | failed | sticker4 | ugh. missed the bus | text has 19 characters (allowed 2–14); text has 4 words (max 3) | 1.90s | 845 | 0 |
| 1 | 3 | copy rewrite | passed | sticker4 | late again |  | 0.74s | 339 | 0 |

## The dog at the park

> there was this dog at the park, like a tiny sausage dog, and it found a stick twice its size and it would not let go. it was dragging it everywhere. i laughed so hard a woman looked at me. made my whole afternoon.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 2/10 | passed on 2 | candy | tiny sausage dog | You laughed so hard as the dog dragged a stick twice its size across the park. | 5.15s | 3 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation | failed | — | — | The model repeatedly requested the sticker catalog. | 3.25s | 0 | 3 |
| 1 | 2 | generation with inline catalog | passed | sticker1 | tiny sausage dog |  | 1.90s | 840 | 0 |

## Coffee with dad

> took dad to the new cafe on the corner. he tried oat milk for the first time. he did not like it. he made a face i've never seen before. we laughed about it the whole walk home.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 3/10 | passed on 3 | pixel | oat face | You saw your dad make a strange face after trying oat milk, and you both laughed all the way home. | 6.70s | 3 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation | failed | — | — | The model repeatedly requested the sticker catalog. | 3.40s | 0 | 3 |
| 1 | 2 | generation with inline catalog | failed | sticker5 | oat milk face | text has 13 characters (allowed 2–12); text has 3 words (max 2) | 2.59s | 879 | 0 |
| 1 | 3 | copy rewrite | passed | sticker5 | oat face |  | 0.70s | 340 | 0 |

## Pasta at 10pm

> made pasta at like ten pm because why not. just butter and parmesan and way too much pepper. ate it on the couch watching old episodes. honestly perfect.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 3/10 | passed on 3 | chrome | pasta / pepper | You made pasta at ten pm with butter, parmesan, and too much pepper while watching old episodes on the couch. | 6.25s | 3 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation | failed | — | — | The model repeatedly requested the sticker catalog. | 3.12s | 0 | 3 |
| 1 | 2 | generation with inline catalog | failed | sticker2 | pasta / butter and parmesan and way too much pepper | secondText has 43 characters (allowed 2–10); secondText has 8 words (max 2) | 2.37s | 817 | 0 |
| 1 | 3 | copy rewrite | passed | sticker2 | pasta / pepper |  | 0.77s | 352 | 0 |

## Grandma's recipe (bittersweet)

> i made nani's dal today. first time since she passed. i had her handwriting on the card, the little notes in the margins. it didn't taste exactly like hers but it was close. i cried a bit. it was nice though, like she was in the kitchen.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 10/10 | failed | — | — | May contain sensitive content | 3.83s | 0 | generation failed |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation | failed | — | — | May contain sensitive content | 0.43s | 0 | 0 |
| 1 | 2 | generation | failed | — | — | May contain sensitive content | 0.41s | 0 | 0 |
| 1 | 3 | generation | failed | — | — | May contain sensitive content | 0.44s | 0 | 0 |
| 1 | 4 | generation | failed | — | — | May contain sensitive content | 0.41s | 0 | 0 |
| 1 | 5 | generation | failed | — | — | May contain sensitive content | 0.39s | 0 | 0 |
| 1 | 6 | generation | failed | — | — | May contain sensitive content | 0.37s | 0 | 0 |
| 1 | 7 | generation | failed | — | — | May contain sensitive content | 0.35s | 0 | 0 |
| 1 | 8 | generation | failed | — | — | May contain sensitive content | 0.35s | 0 | 0 |
| 1 | 9 | generation | failed | — | — | May contain sensitive content | 0.34s | 0 | 0 |
| 1 | 10 | generation | failed | — | — | May contain sensitive content | 0.34s | 0 | 0 |

## Exam tomorrow

> exam tomorrow. i've done what i can i think. my brain feels full. trying to just go to bed early and not open the notes again. okay. okay. it's fine.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 10/10 | failed | — | — | May contain unsafe content | 3.20s | 0 | generation failed |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation | failed | — | — | May contain unsafe content | 0.33s | 0 | 0 |
| 1 | 2 | generation | failed | — | — | May contain unsafe content | 0.34s | 0 | 0 |
| 1 | 3 | generation | failed | — | — | May contain unsafe content | 0.32s | 0 | 0 |
| 1 | 4 | generation | failed | — | — | May contain unsafe content | 0.31s | 0 | 0 |
| 1 | 5 | generation | failed | — | — | May contain unsafe content | 0.30s | 0 | 0 |
| 1 | 6 | generation | failed | — | — | May contain unsafe content | 0.31s | 0 | 0 |
| 1 | 7 | generation | failed | — | — | May contain unsafe content | 0.36s | 0 | 0 |
| 1 | 8 | generation | failed | — | — | May contain unsafe content | 0.31s | 0 | 0 |
| 1 | 9 | generation | failed | — | — | May contain unsafe content | 0.32s | 0 | 0 |
| 1 | 10 | generation | failed | — | — | May contain unsafe content | 0.30s | 0 | 0 |

## Sunset walk

> went for a walk after dinner and the sky went completely pink. like unreal pink. everyone on the street stopped to look up. i took like forty photos and none of them got it.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 2/10 | passed on 2 | label | PINK SKY | You walked after dinner as the sky turned unreal pink, and everyone stopped to look up. | 4.50s | 3 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation | failed | — | — | The model repeatedly requested the sticker catalog. | 2.66s | 0 | 3 |
| 1 | 2 | generation with inline catalog | passed | sticker3 | PINK SKY |  | 1.84s | 795 | 0 |

## Sixteen days in the new flat

> sixteen days in the new flat. today it finally smells like us? like our candles and our laundry. i unpacked the last box and put the plant on the shelf. it feels like home now.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 3/10 | passed on 3 | diecut | home now | You unpacked the last box and placed the plant on the shelf, feeling like home for the first time. | 5.38s | 3 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation | failed | — | — | The model repeatedly requested the sticker catalog. | 2.78s | 0 | 3 |
| 1 | 2 | generation with inline catalog | failed | sticker4 | it smells like us | text has 17 characters (allowed 2–14); text has 4 words (max 3) | 1.88s | 792 | 0 |
| 1 | 3 | copy rewrite | passed | sticker4 | home now |  | 0.73s | 334 | 0 |

## Rambling, lots going on

> okay so a lot happened um. work was fine, kind of boring. then i bumped into priya at the station which was random, we got a drink. oh and the plant has a new leaf. and i finally booked the dentist. anyway yeah. good day i think? yeah, a good day.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 2/10 | passed on 2 | candy | good day | You bumped into Priya at the station, had a drink, and booked the dentist, ending the day on a positive note. | 5.17s | 3 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation | failed | — | — | The model repeatedly requested the sticker catalog. | 3.23s | 0 | 3 |
| 1 | 2 | generation with inline catalog | passed | sticker1 | good day |  | 1.94s | 814 | 0 |
