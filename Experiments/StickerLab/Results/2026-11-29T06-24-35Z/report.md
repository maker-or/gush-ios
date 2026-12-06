# Sticker picks, on-device model

2026-11-29T06-24-35Z · context 8192 tokens · instructions + tool schema 259 tokens · catalog 580 tokens · order: sticker1=candy, sticker2=chrome, sticker3=label, sticker4=diecut, sticker5=pixel, sticker6=disc, sticker7=badge, sticker8=collage, sticker9=texts, sticker10=arcade · rolling seven-day history, 1 attempts per simulated day

```
runs: 15 · failed: 3 · skipped, no eligible styles: 0
within the sticker's rules: 12/15
called the catalog tool: 13/15 · exactly once: 0 · total calls: 39
model sessions: 66 · retry sessions: 51 · still failing at 10 chances: 3
passes by attempt: attempt 2 → 2, attempt 3 → 9, attempt 5 → 1
first-pass time: median 2.52s · max 3.24s · 15 attempts
retry session time: median 0.61s · max 2.46s · 51 attempts
total time for model attempts: median 4.99s · max 9.19s · 15 attempts · sum 78.27s
first-pass tokens for returned picks: mean 0 · max 0 of 8192 (0%)
```

## Daily style availability

| day | note | eligible IDs before the pick | displayed material |
|---|---|---|---|
| 1 | car-cry | sticker1, sticker2, sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | candy |
| 2 | got-the-job | sticker2, sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | label |
| 3 | lunch-sam | sticker2, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | diecut |
| 4 | gym-back | sticker2, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | chrome |
| 5 | said-no | sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | texts |
| 6 | quiet-morning | sticker5, sticker6, sticker7, sticker8, sticker10 | pixel |
| 7 | rainy-commute | sticker6, sticker7, sticker8, sticker10 | disc |
| 8 | dog-park | sticker1, sticker7, sticker8, sticker10 | candy |
| 9 | dad-cafe | sticker3, sticker7, sticker8, sticker10 | — |
| 10 | late-pasta | sticker3, sticker4, sticker7, sticker8, sticker10 | label |
| 11 | grandma-recipe | sticker2, sticker4, sticker7, sticker8, sticker10 | — |
| 12 | exam-nerves | sticker2, sticker4, sticker7, sticker8, sticker9, sticker10 | — |
| 13 | sunset-walk | sticker2, sticker4, sticker5, sticker7, sticker8, sticker9, sticker10 | chrome |
| 14 | sixteen-days | sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | diecut |
| 15 | ramble | sticker1, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | candy |

## Crying in the car (the good kind)

> okay so um i cried in the car this morning before work. but like the good kind? that song came on, the one from the wedding, and it just happened. i sat in the parking lot for a minute after. felt lighter honestly.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 3/10 | passed on 3 | candy | good song | You sat in the parking lot feeling lighter after crying in the car before work. | 5.22s | 3 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation | failed | — | — | The model repeatedly requested the sticker catalog. | 2.79s | 0 | 3 |
| 1 | 2 | generation with inline catalog | failed | sticker1 | the song from the wedding | text has 25 characters (allowed 2–20); text has 5 words (max 3) | 1.84s | 1054 | 0 |
| 1 | 3 | copy rewrite | passed | sticker1 | good song |  | 0.59s | 346 | 0 |

## Got the job

> I GOT IT. oh my god i got the job. they just called, i'm literally shaking. i've been waiting three weeks and i thought i bombed the second interview. i start in january. i have to call my mum.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 5/10 | passed on 5 | label | Got the job! | You are shaking with joy as you realize you got the job after three weeks of waiting. | 6.79s | 3 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation | failed | — | — | The model repeatedly requested the sticker catalog. | 3.07s | 0 | 3 |
| 1 | 2 | generation with inline catalog | failed | sticker3 | I GOT THE JOB! | text exceeds 12 characters on a line | 1.85s | 1004 | 0 |
| 1 | 3 | copy rewrite | failed | sticker3 | I GOT THE JOB | text exceeds 12 characters on a line | 0.57s | 351 | 0 |
| 1 | 4 | copy rewrite | failed | sticker3 | YES! \| January start | text exceeds 12 characters on a line | 0.71s | 353 | 0 |
| 1 | 5 | copy rewrite | passed | sticker3 | Got the job! |  | 0.58s | 350 | 0 |

## Lunch with Sam

> had lunch with sam today at that little ramen place. we haven't properly caught up in like months. she said yes to the trip!! we're actually going to lisbon in march. still can't believe it.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 3/10 | passed on 3 | diecut | lisbon trip | You heard Sam say yes to the trip to Lisbon in March, and you couldn't believe it. | 4.92s | 3 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation | failed | — | — | The model repeatedly requested the sticker catalog. | 2.53s | 0 | 3 |
| 1 | 2 | generation with inline catalog | failed | sticker4 | lisbon in march | text has 15 characters (allowed 2–14) | 1.83s | 935 | 0 |
| 1 | 3 | copy rewrite | passed | sticker4 | lisbon trip |  | 0.57s | 331 | 0 |

## Back at the gym

> first time back at the gym in like six weeks. legs are jelly. i almost turned around in the car park but i went in. did the whole thing. i'm gonna be so sore tomorrow but whatever.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 3/10 | passed on 3 | chrome | back / car park | You returned to the gym after six weeks, feeling weak but pushing through the whole session. | 5.41s | 3 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation | failed | — | — | The model repeatedly requested the sticker catalog. | 2.81s | 0 | 3 |
| 1 | 2 | generation with inline catalog | failed | sticker2 | legs are jelly / i almost turned around | text has 14 characters (allowed 2–7); text has 3 words (max 1); secondText has 22 characters (allowed 2–10); secondText has 4 words (max 2) | 1.85s | 878 | 0 |
| 1 | 3 | copy rewrite | passed | sticker2 | back / car park |  | 0.75s | 427 | 0 |

## Said no to the extra project

> so i said no. to the extra project. my manager asked again and i just said i can't take it on right now. my heart was pounding. but she was totally fine about it?? why was i so scared. felt kind of great after.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 3/10 | passed on 3 | texts | said no \| heart racing | You stood firm against the extra project, feeling fear fade into relief. | 4.91s | 3 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation | failed | — | — | The model repeatedly requested the sticker catalog. | 2.49s | 0 | 3 |
| 1 | 2 | generation with inline catalog | failed | sticker9 | i said no \| my heart was pounding | text exceeds 20 characters on a line | 1.73s | 795 | 0 |
| 1 | 3 | copy rewrite | passed | sticker9 | said no \| heart racing |  | 0.68s | 360 | 0 |

## A quiet morning

> nothing big. just... woke up before everyone, made coffee, sat by the window and watched it get light. no phone. it was really quiet. i want more mornings like that.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 3/10 | passed on 3 | pixel | early light | You woke up early, made coffee, and watched the light come in the quiet window. | 4.53s | 3 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation | failed | — | — | The model repeatedly requested the sticker catalog. | 2.30s | 0 | 3 |
| 1 | 2 | generation with inline catalog | failed | sticker5 | quiet morning | text has 13 characters (allowed 2–12) | 1.65s | 707 | 0 |
| 1 | 3 | copy rewrite | passed | sticker5 | early light |  | 0.58s | 318 | 0 |

## Rainy commute, bad mood

> ugh. missed the bus by like ten seconds, it started pouring, my shoes are soaked. and then the next bus was full. i don't know. long day already and it's nine a.m.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 3/10 | passed on 3 | disc | missed bus | You missed the bus by ten seconds as it started pouring and the next one was full. | 4.63s | 3 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation | failed | — | — | The model repeatedly requested the sticker catalog. | 2.33s | 0 | 3 |
| 1 | 2 | generation with inline catalog | failed | sticker6 | ugh. missed the bus | text has 19 characters (allowed 2–14); text has 4 words (max 3) | 1.56s | 667 | 0 |
| 1 | 3 | copy rewrite | passed | sticker6 | missed bus |  | 0.74s | 349 | 0 |

## The dog at the park

> there was this dog at the park, like a tiny sausage dog, and it found a stick twice its size and it would not let go. it was dragging it everywhere. i laughed so hard a woman looked at me. made my whole afternoon.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 2/10 | passed on 2 | candy | tiny sausage dog | You saw a tiny sausage dog dragging a stick twice its size, making your afternoon unforgettable. | 4.08s | 3 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation | failed | — | — | The model repeatedly requested the sticker catalog. | 2.50s | 0 | 3 |
| 1 | 2 | generation with inline catalog | passed | sticker1 | tiny sausage dog |  | 1.58s | 668 | 0 |

## Coffee with dad

> took dad to the new cafe on the corner. he tried oat milk for the first time. he did not like it. he made a face i've never seen before. we laughed about it the whole walk home.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 10/10 | failed | label | — | Sticker rules still failed after the copy retry. | 9.19s | 3 | text has 21 characters (allowed 2–20); text has 5 words (max 4); text must have text on every line; text exceeds 12 characters on a line |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation | failed | — | — | The model repeatedly requested the sticker catalog. | 2.48s | 0 | 3 |
| 1 | 2 | generation with inline catalog | failed | sticker3 | OAT MILK FACE | text exceeds 12 characters on a line | 1.75s | 693 | 0 |
| 1 | 3 | copy rewrite | failed | sticker3 | Oat milk face \| | text must have text on every line; text exceeds 12 characters on a line | 0.61s | 348 | 0 |
| 1 | 4 | copy rewrite | failed | sticker3 | dad's oat milk face \| | text must have text on every line; text exceeds 12 characters on a line | 0.67s | 361 | 0 |
| 1 | 5 | copy rewrite | failed | sticker3 | dad's oat milk face \| | text must have text on every line; text exceeds 12 characters on a line | 0.62s | 363 | 0 |
| 1 | 6 | copy rewrite | failed | sticker3 | oat milk face \| | text must have text on every line; text exceeds 12 characters on a line | 0.62s | 359 | 0 |
| 1 | 7 | copy rewrite | failed | sticker3 | dad tried oat milk \| | text must have text on every line; text exceeds 12 characters on a line | 0.61s | 357 | 0 |
| 1 | 8 | copy rewrite | failed | sticker3 | dad tried oat milk \| | text must have text on every line; text exceeds 12 characters on a line | 0.57s | 357 | 0 |
| 1 | 9 | copy rewrite | failed | sticker3 | dad at new cafe \| | text must have text on every line; text exceeds 12 characters on a line | 0.65s | 357 | 0 |
| 1 | 10 | copy rewrite | failed | sticker3 | took dad to new cafe \| | text has 21 characters (allowed 2–20); text has 5 words (max 4); text must have text on every line; text exceeds 12 characters on a line | 0.61s | 359 | 0 |

## Pasta at 10pm

> made pasta at like ten pm because why not. just butter and parmesan and way too much pepper. ate it on the couch watching old episodes. honestly perfect.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 3/10 | passed on 3 | label | pasta good | You made pasta at ten pm with butter, parmesan, and too much pepper, eating it on the couch while watching old episodes. | 4.99s | 3 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation | failed | — | — | The model repeatedly requested the sticker catalog. | 2.52s | 0 | 3 |
| 1 | 2 | generation with inline catalog | failed | sticker3 | pasta perfect | text exceeds 12 characters on a line | 1.71s | 740 | 0 |
| 1 | 3 | copy rewrite | passed | sticker3 | pasta good |  | 0.76s | 327 | 0 |

## Grandma's recipe (bittersweet)

> i made nani's dal today. first time since she passed. i had her handwriting on the card, the little notes in the margins. it didn't taste exactly like hers but it was close. i cried a bit. it was nice though, like she was in the kitchen.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 10/10 | failed | — | — | May contain sensitive content | 3.42s | 0 | generation failed |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation | failed | — | — | May contain sensitive content | 0.39s | 0 | 0 |
| 1 | 2 | generation | failed | — | — | May contain sensitive content | 0.34s | 0 | 0 |
| 1 | 3 | generation | failed | — | — | May contain sensitive content | 0.37s | 0 | 0 |
| 1 | 4 | generation | failed | — | — | May contain sensitive content | 0.36s | 0 | 0 |
| 1 | 5 | generation | failed | — | — | May contain sensitive content | 0.33s | 0 | 0 |
| 1 | 6 | generation | failed | — | — | May contain sensitive content | 0.34s | 0 | 0 |
| 1 | 7 | generation | failed | — | — | May contain sensitive content | 0.32s | 0 | 0 |
| 1 | 8 | generation | failed | — | — | May contain sensitive content | 0.32s | 0 | 0 |
| 1 | 9 | generation | failed | — | — | May contain sensitive content | 0.32s | 0 | 0 |
| 1 | 10 | generation | failed | — | — | May contain sensitive content | 0.32s | 0 | 0 |

## Exam tomorrow

> exam tomorrow. i've done what i can i think. my brain feels full. trying to just go to bed early and not open the notes again. okay. okay. it's fine.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 10/10 | failed | — | — | May contain unsafe content | 3.01s | 0 | generation failed |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation | failed | — | — | May contain unsafe content | 0.29s | 0 | 0 |
| 1 | 2 | generation | failed | — | — | May contain unsafe content | 0.29s | 0 | 0 |
| 1 | 3 | generation | failed | — | — | May contain unsafe content | 0.30s | 0 | 0 |
| 1 | 4 | generation | failed | — | — | May contain unsafe content | 0.29s | 0 | 0 |
| 1 | 5 | generation | failed | — | — | May contain unsafe content | 0.30s | 0 | 0 |
| 1 | 6 | generation | failed | — | — | May contain unsafe content | 0.30s | 0 | 0 |
| 1 | 7 | generation | failed | — | — | May contain unsafe content | 0.30s | 0 | 0 |
| 1 | 8 | generation | failed | — | — | May contain unsafe content | 0.31s | 0 | 0 |
| 1 | 9 | generation | failed | — | — | May contain unsafe content | 0.31s | 0 | 0 |
| 1 | 10 | generation | failed | — | — | May contain unsafe content | 0.31s | 0 | 0 |

## Sunset walk

> went for a walk after dinner and the sky went completely pink. like unreal pink. everyone on the street stopped to look up. i took like forty photos and none of them got it.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 3/10 | passed on 3 | chrome | pink / sky | You walked after dinner as the sky turned completely pink, and everyone stopped to look up. | 5.30s | 3 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation | failed | — | — | The model repeatedly requested the sticker catalog. | 2.69s | 0 | 3 |
| 1 | 2 | generation with inline catalog | failed | sticker2 | pink / like unreal pink | secondText has 16 characters (allowed 2–10); secondText has 3 words (max 2) | 1.92s | 870 | 0 |
| 1 | 3 | copy rewrite | passed | sticker2 | pink / sky |  | 0.69s | 353 | 0 |

## Sixteen days in the new flat

> sixteen days in the new flat. today it finally smells like us? like our candles and our laundry. i unpacked the last box and put the plant on the shelf. it feels like home now.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 3/10 | passed on 3 | diecut | home now | You unpacked the last box and placed the plant on the shelf, feeling your new flat finally smell like home. | 6.25s | 3 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation | failed | — | — | The model repeatedly requested the sticker catalog. | 3.24s | 0 | 3 |
| 1 | 2 | generation with inline catalog | failed | sticker4 | it smells like us | text has 17 characters (allowed 2–14); text has 4 words (max 3) | 2.20s | 847 | 0 |
| 1 | 3 | copy rewrite | passed | sticker4 | home now |  | 0.81s | 334 | 0 |

## Rambling, lots going on

> okay so a lot happened um. work was fine, kind of boring. then i bumped into priya at the station which was random, we got a drink. oh and the plant has a new leaf. and i finally booked the dentist. anyway yeah. good day i think? yeah, a good day.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 2/10 | passed on 2 | candy | good day | You bumped into Priya at the station, got a drink, saw the plant’s new leaf, and booked the dentist—it was a good day. | 5.63s | 3 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation | failed | — | — | The model repeatedly requested the sticker catalog. | 3.17s | 0 | 3 |
| 1 | 2 | generation with inline catalog | passed | sticker1 | good day |  | 2.46s | 869 | 0 |
