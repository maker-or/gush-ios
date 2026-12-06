# Sticker picks, on-device model

2026-11-29T06-23-15Z · context 8192 tokens · instructions + tool schema 259 tokens · catalog 580 tokens · order: sticker1=candy, sticker2=chrome, sticker3=label, sticker4=diecut, sticker5=pixel, sticker6=disc, sticker7=badge, sticker8=collage, sticker9=texts, sticker10=arcade · rolling seven-day history, 1 attempts per simulated day

```
runs: 15 · failed: 4 · skipped, no eligible styles: 0
within the sticker's rules: 11/15
called the catalog tool: 13/15 · exactly once: 0 · total calls: 39
model sessions: 71 · retry sessions: 56 · still failing at 10 chances: 4
passes by attempt: attempt 2 → 4, attempt 3 → 5, attempt 4 → 2
first-pass time: median 2.76s · max 3.70s · 15 attempts
retry session time: median 0.63s · max 2.17s · 56 attempts
total time for model attempts: median 4.85s · max 10.25s · 15 attempts · sum 81.40s
first-pass tokens for returned picks: mean 0 · max 0 of 8192 (0%)
```

## Daily style availability

| day | note | eligible IDs before the pick | displayed material |
|---|---|---|---|
| 1 | car-cry | sticker1, sticker2, sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | diecut |
| 2 | got-the-job | sticker1, sticker2, sticker3, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | candy |
| 3 | lunch-sam | sticker2, sticker3, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | chrome |
| 4 | gym-back | sticker3, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | — |
| 5 | said-no | sticker3, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | — |
| 6 | quiet-morning | sticker3, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | label |
| 7 | rainy-commute | sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | pixel |
| 8 | dog-park | sticker4, sticker6, sticker7, sticker8, sticker9, sticker10 | diecut |
| 9 | dad-cafe | sticker1, sticker6, sticker7, sticker8, sticker9, sticker10 | texts |
| 10 | late-pasta | sticker1, sticker2, sticker6, sticker7, sticker8, sticker10 | candy |
| 11 | grandma-recipe | sticker2, sticker6, sticker7, sticker8, sticker10 | — |
| 12 | exam-nerves | sticker2, sticker6, sticker7, sticker8, sticker10 | — |
| 13 | sunset-walk | sticker2, sticker3, sticker6, sticker7, sticker8, sticker10 | chrome |
| 14 | sixteen-days | sticker3, sticker5, sticker6, sticker7, sticker8, sticker10 | label |
| 15 | ramble | sticker4, sticker5, sticker6, sticker7, sticker8, sticker10 | diecut |

## Crying in the car (the good kind)

> okay so um i cried in the car this morning before work. but like the good kind? that song came on, the one from the wedding, and it just happened. i sat in the parking lot for a minute after. felt lighter honestly.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 2/10 | passed on 2 | diecut | lighter | You sat in the parking lot feeling lighter after crying in the car to the wedding song. | 5.64s | 3 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation | failed | — | — | The model repeatedly requested the sticker catalog. | 3.70s | 0 | 3 |
| 1 | 2 | generation with inline catalog | passed | sticker4 | lighter |  | 1.94s | 1070 | 0 |

## Got the job

> I GOT IT. oh my god i got the job. they just called, i'm literally shaking. i've been waiting three weeks and i thought i bombed the second interview. i start in january. i have to call my mum.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 4/10 | passed on 4 | candy | job secured | You’re shaking with joy as you realize you got the job after waiting three weeks. | 6.31s | 3 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation | failed | — | — | The model repeatedly requested the sticker catalog. | 3.29s | 0 | 3 |
| 1 | 2 | generation with inline catalog | failed | sticker1 | I GOT IT | text should be lowercase | 1.80s | 998 | 0 |
| 1 | 3 | copy rewrite | failed | sticker1 | i got the job | text has 4 words (max 3) | 0.63s | 327 | 0 |
| 1 | 4 | copy rewrite | passed | sticker1 | job secured |  | 0.59s | 330 | 0 |

## Lunch with Sam

> had lunch with sam today at that little ramen place. we haven't properly caught up in like months. she said yes to the trip!! we're actually going to lisbon in march. still can't believe it.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 3/10 | passed on 3 | chrome | lisbon / lisbon | You learned that you and Sam are going to Lisbon in March after catching up at the ramen place. | 5.47s | 3 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation | failed | — | — | The model repeatedly requested the sticker catalog. | 3.02s | 0 | 3 |
| 1 | 2 | generation with inline catalog | failed | sticker2 | lisbon / we're actually going to lisbon in march | secondText has 39 characters (allowed 2–10); secondText has 7 words (max 2) | 1.89s | 957 | 0 |
| 1 | 3 | copy rewrite | passed | sticker2 | lisbon / lisbon |  | 0.56s | 374 | 0 |

## Back at the gym

> first time back at the gym in like six weeks. legs are jelly. i almost turned around in the car park but i went in. did the whole thing. i'm gonna be so sore tomorrow but whatever.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 10/10 | failed | label | — | Sticker rules still failed after the copy retry. | 10.25s | 3 | text has 23 characters (allowed 2–20); text has 5 words (max 4) |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation | failed | — | — | The model repeatedly requested the sticker catalog. | 2.96s | 0 | 3 |
| 1 | 2 | generation with inline catalog | failed | sticker3 | Back at the gym—legs are jelly \| I went in | text has 41 characters (allowed 2–20); text has 9 words (max 4); text exceeds 12 characters on a line | 1.97s | 864 | 0 |
| 1 | 3 | copy rewrite | failed | sticker3 | Back at gym \| legs jelly | text has 23 characters (allowed 2–20); text has 5 words (max 4) | 0.67s | 383 | 0 |
| 1 | 4 | copy rewrite | failed | sticker3 | Back at gym \| legs jelly | text has 23 characters (allowed 2–20); text has 5 words (max 4) | 0.67s | 367 | 0 |
| 1 | 5 | copy rewrite | failed | sticker3 | Back at gym \| legs jelly | text has 23 characters (allowed 2–20); text has 5 words (max 4) | 0.66s | 367 | 0 |
| 1 | 6 | copy rewrite | failed | sticker3 | Back at gym \| legs jelly | text has 23 characters (allowed 2–20); text has 5 words (max 4) | 0.66s | 367 | 0 |
| 1 | 7 | copy rewrite | failed | sticker3 | Back at gym \| legs jelly | text has 23 characters (allowed 2–20); text has 5 words (max 4) | 0.68s | 367 | 0 |
| 1 | 8 | copy rewrite | failed | sticker3 | Back at gym \| legs jelly | text has 23 characters (allowed 2–20); text has 5 words (max 4) | 0.64s | 367 | 0 |
| 1 | 9 | copy rewrite | failed | sticker3 | Back at gym \| legs jelly | text has 23 characters (allowed 2–20); text has 5 words (max 4) | 0.67s | 367 | 0 |
| 1 | 10 | copy rewrite | failed | sticker3 | Back at gym \| legs jelly | text has 23 characters (allowed 2–20); text has 5 words (max 4) | 0.68s | 367 | 0 |

## Said no to the extra project

> so i said no. to the extra project. my manager asked again and i just said i can't take it on right now. my heart was pounding. but she was totally fine about it?? why was i so scared. felt kind of great after.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 10/10 | failed | label | — | Sticker rules still failed after the copy retry. | 9.60s | 3 | text has 23 characters (allowed 2–20); text exceeds 12 characters on a line |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation | failed | — | — | The model repeatedly requested the sticker catalog. | 2.78s | 0 | 3 |
| 1 | 2 | generation with inline catalog | failed | sticker3 | i said no \| felt great | text has 21 characters (allowed 2–20); text has 5 words (max 4) | 1.76s | 865 | 0 |
| 1 | 3 | copy rewrite | failed | sticker3 | said no \| heart pounding | text has 23 characters (allowed 2–20); text exceeds 12 characters on a line | 0.66s | 374 | 0 |
| 1 | 4 | copy rewrite | failed | sticker3 | said no \| heart pounding | text has 23 characters (allowed 2–20); text exceeds 12 characters on a line | 0.62s | 372 | 0 |
| 1 | 5 | copy rewrite | failed | sticker3 | said no \| heart pounding | text has 23 characters (allowed 2–20); text exceeds 12 characters on a line | 0.64s | 372 | 0 |
| 1 | 6 | copy rewrite | failed | sticker3 | said no \| heart pounding | text has 23 characters (allowed 2–20); text exceeds 12 characters on a line | 0.63s | 372 | 0 |
| 1 | 7 | copy rewrite | failed | sticker3 | said no \| heart pounding | text has 23 characters (allowed 2–20); text exceeds 12 characters on a line | 0.60s | 372 | 0 |
| 1 | 8 | copy rewrite | failed | sticker3 | said no \| heart pounding | text has 23 characters (allowed 2–20); text exceeds 12 characters on a line | 0.68s | 372 | 0 |
| 1 | 9 | copy rewrite | failed | sticker3 | said no \| heart pounding | text has 23 characters (allowed 2–20); text exceeds 12 characters on a line | 0.63s | 372 | 0 |
| 1 | 10 | copy rewrite | failed | sticker3 | said no \| heart pounding | text has 23 characters (allowed 2–20); text exceeds 12 characters on a line | 0.61s | 372 | 0 |

## A quiet morning

> nothing big. just... woke up before everyone, made coffee, sat by the window and watched it get light. no phone. it was really quiet. i want more mornings like that.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 3/10 | passed on 3 | label | early light \| still | You woke up early, made coffee, and watched the quiet dawn light up the window. | 4.85s | 3 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation | failed | — | — | The model repeatedly requested the sticker catalog. | 2.38s | 0 | 3 |
| 1 | 2 | generation with inline catalog | failed | sticker3 | quiet morning \| light spilling | text has 29 characters (allowed 2–20); text exceeds 12 characters on a line | 1.78s | 854 | 0 |
| 1 | 3 | copy rewrite | passed | sticker3 | early light \| still |  | 0.68s | 355 | 0 |

## Rainy commute, bad mood

> ugh. missed the bus by like ten seconds, it started pouring, my shoes are soaked. and then the next bus was full. i don't know. long day already and it's nine a.m.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 3/10 | passed on 3 | pixel | late again | You missed the bus by ten seconds as it started pouring and your shoes got soaked. | 4.55s | 3 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation | failed | — | — | The model repeatedly requested the sticker catalog. | 2.37s | 0 | 3 |
| 1 | 2 | generation with inline catalog | failed | sticker5 | ugh missed bus | text has 14 characters (allowed 2–12); text has 3 words (max 2) | 1.56s | 783 | 0 |
| 1 | 3 | copy rewrite | passed | sticker5 | late again |  | 0.62s | 337 | 0 |

## The dog at the park

> there was this dog at the park, like a tiny sausage dog, and it found a stick twice its size and it would not let go. it was dragging it everywhere. i laughed so hard a woman looked at me. made my whole afternoon.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 4/10 | passed on 4 | diecut | Dog, big stick | You laughed hard as the dog dragged its oversized stick, making your afternoon unforgettable. | 6.30s | 3 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation | failed | — | — | The model repeatedly requested the sticker catalog. | 2.82s | 0 | 3 |
| 1 | 2 | generation with inline catalog | failed | sticker4 | That tiny sausage dog dragged its oversized stick, making you laugh until a woman stared. | text has 89 characters (allowed 2–14); text has 15 words (max 3) | 2.17s | 805 | 0 |
| 1 | 3 | copy rewrite | failed | sticker4 | Tiny dog, big stick | text has 19 characters (allowed 2–14); text has 4 words (max 3) | 0.72s | 362 | 0 |
| 1 | 4 | copy rewrite | passed | sticker4 | Dog, big stick |  | 0.58s | 348 | 0 |

## Coffee with dad

> took dad to the new cafe on the corner. he tried oat milk for the first time. he did not like it. he made a face i've never seen before. we laughed about it the whole walk home.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 3/10 | passed on 3 | texts | dad frowned \| we laughed home | You saw your dad make a strange face after trying oat milk and you both laughed on the way home. | 5.08s | 3 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation | failed | — | — | The model repeatedly requested the sticker catalog. | 2.46s | 0 | 3 |
| 1 | 2 | generation with inline catalog | failed | sticker9 | dad made a face \| we laughed the whole walk home | text has 47 characters (allowed 2–40); text exceeds 20 characters on a line | 1.95s | 796 | 0 |
| 1 | 3 | copy rewrite | passed | sticker9 | dad frowned \| we laughed home |  | 0.67s | 372 | 0 |

## Pasta at 10pm

> made pasta at like ten pm because why not. just butter and parmesan and way too much pepper. ate it on the couch watching old episodes. honestly perfect.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 2/10 | passed on 2 | candy | perfect | You made pasta late at night with butter, parmesan, and too much pepper, then ate it on the couch while watching old episodes. | 4.63s | 3 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation | failed | — | — | The model repeatedly requested the sticker catalog. | 2.76s | 0 | 3 |
| 1 | 2 | generation with inline catalog | passed | sticker1 | perfect |  | 1.87s | 800 | 0 |

## Grandma's recipe (bittersweet)

> i made nani's dal today. first time since she passed. i had her handwriting on the card, the little notes in the margins. it didn't taste exactly like hers but it was close. i cried a bit. it was nice though, like she was in the kitchen.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 10/10 | failed | — | — | May contain sensitive content | 2.84s | 0 | generation failed |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation | failed | — | — | May contain sensitive content | 0.32s | 0 | 0 |
| 1 | 2 | generation | failed | — | — | May contain sensitive content | 0.28s | 0 | 0 |
| 1 | 3 | generation | failed | — | — | May contain sensitive content | 0.28s | 0 | 0 |
| 1 | 4 | generation | failed | — | — | May contain sensitive content | 0.28s | 0 | 0 |
| 1 | 5 | generation | failed | — | — | May contain sensitive content | 0.27s | 0 | 0 |
| 1 | 6 | generation | failed | — | — | May contain sensitive content | 0.28s | 0 | 0 |
| 1 | 7 | generation | failed | — | — | May contain sensitive content | 0.29s | 0 | 0 |
| 1 | 8 | generation | failed | — | — | May contain sensitive content | 0.28s | 0 | 0 |
| 1 | 9 | generation | failed | — | — | May contain sensitive content | 0.28s | 0 | 0 |
| 1 | 10 | generation | failed | — | — | May contain sensitive content | 0.29s | 0 | 0 |

## Exam tomorrow

> exam tomorrow. i've done what i can i think. my brain feels full. trying to just go to bed early and not open the notes again. okay. okay. it's fine.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 10/10 | failed | — | — | May contain unsafe content | 2.58s | 0 | generation failed |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation | failed | — | — | May contain unsafe content | 0.25s | 0 | 0 |
| 1 | 2 | generation | failed | — | — | May contain unsafe content | 0.25s | 0 | 0 |
| 1 | 3 | generation | failed | — | — | May contain unsafe content | 0.27s | 0 | 0 |
| 1 | 4 | generation | failed | — | — | May contain unsafe content | 0.26s | 0 | 0 |
| 1 | 5 | generation | failed | — | — | May contain unsafe content | 0.28s | 0 | 0 |
| 1 | 6 | generation | failed | — | — | May contain unsafe content | 0.27s | 0 | 0 |
| 1 | 7 | generation | failed | — | — | May contain unsafe content | 0.25s | 0 | 0 |
| 1 | 8 | generation | failed | — | — | May contain unsafe content | 0.25s | 0 | 0 |
| 1 | 9 | generation | failed | — | — | May contain unsafe content | 0.25s | 0 | 0 |
| 1 | 10 | generation | failed | — | — | May contain unsafe content | 0.25s | 0 | 0 |

## Sunset walk

> went for a walk after dinner and the sky went completely pink. like unreal pink. everyone on the street stopped to look up. i took like forty photos and none of them got it.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 3/10 | passed on 3 | chrome | pink / sky | You walked after dinner as the sky turned unreal pink, stopping everyone to look up. | 4.69s | 3 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation | failed | — | — | The model repeatedly requested the sticker catalog. | 2.40s | 0 | 3 |
| 1 | 2 | generation with inline catalog | failed | sticker2 | pink / the sky turned pink | secondText has 19 characters (allowed 2–10); secondText has 4 words (max 2) | 1.70s | 816 | 0 |
| 1 | 3 | copy rewrite | passed | sticker2 | pink / sky |  | 0.58s | 354 | 0 |

## Sixteen days in the new flat

> sixteen days in the new flat. today it finally smells like us? like our candles and our laundry. i unpacked the last box and put the plant on the shelf. it feels like home now.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 2/10 | passed on 2 | label | HOME NOW | You unpacked the last box and put the plant on the shelf, and it finally smelled like you. | 3.95s | 3 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation | failed | — | — | The model repeatedly requested the sticker catalog. | 2.38s | 0 | 3 |
| 1 | 2 | generation with inline catalog | passed | sticker3 | HOME NOW |  | 1.56s | 786 | 0 |

## Rambling, lots going on

> okay so a lot happened um. work was fine, kind of boring. then i bumped into priya at the station which was random, we got a drink. oh and the plant has a new leaf. and i finally booked the dentist. anyway yeah. good day i think? yeah, a good day.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 2/10 | passed on 2 | diecut | good day | You had a random meeting, a drink, a new plant leaf, and booked the dentist—it was a good day. | 4.67s | 3 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation | failed | — | — | The model repeatedly requested the sticker catalog. | 2.81s | 0 | 3 |
| 1 | 2 | generation with inline catalog | passed | sticker4 | good day |  | 1.86s | 802 | 0 |
