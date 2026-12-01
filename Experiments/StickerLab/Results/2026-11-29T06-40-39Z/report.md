# Sticker picks, on-device model

2026-11-29T06-40-39Z · baseline · context 8192 tokens · instructions + tool schema 259 tokens · catalog 580 tokens · order: sticker1=candy, sticker2=chrome, sticker3=label, sticker4=diecut, sticker5=pixel, sticker6=disc, sticker7=badge, sticker8=collage, sticker9=texts, sticker10=arcade · eligibility fixed from Results/2026-11-29T06-24-35Z/results.json

```
runs: 15 · failed: 3 · skipped, no eligible styles: 0
within the sticker's rules: 12/15
called the catalog tool: 13/15 · exactly once: 0 · total calls: 39
model sessions: 69 · retry sessions: 54 · still failing at 10 chances: 1 · guardrail stops: 2
passes by attempt: attempt 2 → 2, attempt 3 → 6, attempt 4 → 3, attempt 5 → 1
first-pass time: median 2.48s · max 3.57s · 15 attempts
retry session time: median 0.60s · max 2.00s · 54 attempts
total time for model attempts: median 4.75s · max 9.65s · 15 attempts · sum 76.35s
time to a valid sticker: median 5.15s · max 6.11s · 12 attempts
first-pass tokens for returned picks: mean 0 · max 0 of 8192 (0%)
```

## Style eligibility

| run | note | eligible IDs before the pick | displayed material |
|---|---|---|---|
| 1 | car-cry | sticker1, sticker2, sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | candy |
| 1 | got-the-job | sticker2, sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | chrome |
| 1 | lunch-sam | sticker2, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | diecut |
| 1 | gym-back | sticker2, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | chrome |
| 1 | said-no | sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | arcade |
| 1 | quiet-morning | sticker5, sticker6, sticker7, sticker8, sticker10 | pixel |
| 1 | rainy-commute | sticker6, sticker7, sticker8, sticker10 | disc |
| 1 | dog-park | sticker1, sticker7, sticker8, sticker10 | candy |
| 1 | dad-cafe | sticker3, sticker7, sticker8, sticker10 | — |
| 1 | late-pasta | sticker3, sticker4, sticker7, sticker8, sticker10 | label |
| 1 | grandma-recipe | sticker2, sticker4, sticker7, sticker8, sticker10 | — |
| 1 | exam-nerves | sticker2, sticker4, sticker7, sticker8, sticker9, sticker10 | — |
| 1 | sunset-walk | sticker2, sticker4, sticker5, sticker7, sticker8, sticker9, sticker10 | chrome |
| 1 | sixteen-days | sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | diecut |
| 1 | ramble | sticker1, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | candy |

## Crying in the car (the good kind)

> okay so um i cried in the car this morning before work. but like the good kind? that song came on, the one from the wedding, and it just happened. i sat in the parking lot for a minute after. felt lighter honestly.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 3/10 | passed on 3 | candy | good song | You sat in the parking lot feeling lighter after crying in the car to the wedding song. | 6.11s | 3 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation | failed | — | — | The model repeatedly requested the sticker catalog. | 3.57s | 0 | 3 |
| 1 | 2 | generation with inline catalog | failed | sticker1 | the song from the wedding | text has 25 characters (allowed 2–20); text has 5 words (max 3) | 1.94s | 1058 | 0 |
| 1 | 3 | copy rewrite | passed | sticker1 | good song |  | 0.60s | 346 | 0 |

## Got the job

> I GOT IT. oh my god i got the job. they just called, i'm literally shaking. i've been waiting three weeks and i thought i bombed the second interview. i start in january. i have to call my mum.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 4/10 | passed on 4 | chrome | jan / mum called | You are shaking with joy as you finally hear you got the job after three weeks of waiting. | 5.88s | 3 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation | failed | — | — | The model repeatedly requested the sticker catalog. | 2.55s | 0 | 3 |
| 1 | 2 | generation with inline catalog | failed | sticker2 | YES / i got the job | text should be lowercase; secondText has 13 characters (allowed 2–10); secondText has 4 words (max 2) | 1.90s | 1010 | 0 |
| 1 | 3 | copy rewrite | failed | sticker2 | january start / mum called | text has 13 characters (allowed 2–7); text has 2 words (max 1) | 0.76s | 415 | 0 |
| 1 | 4 | copy rewrite | passed | sticker2 | jan / mum called |  | 0.67s | 364 | 0 |

## Lunch with Sam

> had lunch with sam today at that little ramen place. we haven't properly caught up in like months. she said yes to the trip!! we're actually going to lisbon in march. still can't believe it.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 4/10 | passed on 4 | diecut | Lisbon trip | You confirmed the Lisbon trip in March, and it still can't be believed. | 5.54s | 3 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation | failed | — | — | The model repeatedly requested the sticker catalog. | 2.77s | 0 | 3 |
| 1 | 2 | generation with inline catalog | failed | sticker4 | Lisbon trip in March! | text has 21 characters (allowed 2–14); text has 4 words (max 3) | 1.63s | 929 | 0 |
| 1 | 3 | copy rewrite | failed | sticker4 | Lisbon in March | text has 15 characters (allowed 2–14) | 0.58s | 345 | 0 |
| 1 | 4 | copy rewrite | passed | sticker4 | Lisbon trip |  | 0.56s | 331 | 0 |

## Back at the gym

> first time back at the gym in like six weeks. legs are jelly. i almost turned around in the car park but i went in. did the whole thing. i'm gonna be so sore tomorrow but whatever.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 3/10 | passed on 3 | chrome | back / park | You returned to the gym after six weeks, feeling weak but pushing through the whole session. | 5.56s | 3 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation | failed | — | — | The model repeatedly requested the sticker catalog. | 2.99s | 0 | 3 |
| 1 | 2 | generation with inline catalog | failed | sticker2 | legs are jelly / i almost turned around | text has 14 characters (allowed 2–7); text has 3 words (max 1); secondText has 22 characters (allowed 2–10); secondText has 4 words (max 2) | 1.88s | 878 | 0 |
| 1 | 3 | copy rewrite | passed | sticker2 | back / park |  | 0.68s | 425 | 0 |

## Said no to the extra project

> so i said no. to the extra project. my manager asked again and i just said i can't take it on right now. my heart was pounding. but she was totally fine about it?? why was i so scared. felt kind of great after.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 5/10 | passed on 5 | arcade | said no | You felt relief as you said no to the extra project, even though your heart was pounding. | 5.91s | 3 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation | failed | — | — | The model repeatedly requested the sticker catalog. | 2.35s | 0 | 3 |
| 1 | 2 | generation with inline catalog | failed | sticker10 | no. i said no | text has 4 words (max 3); text exceeds 8 characters on a line | 1.64s | 801 | 0 |
| 1 | 3 | copy rewrite | failed | sticker10 | said no \| felt great | text has 19 characters (allowed 2–16); text has 4 words (max 3); text exceeds 8 characters on a line | 0.67s | 366 | 0 |
| 1 | 4 | copy rewrite | failed | sticker10 | said no \| heart calm | text has 19 characters (allowed 2–16); text has 4 words (max 3); text exceeds 8 characters on a line | 0.65s | 381 | 0 |
| 1 | 5 | copy rewrite | passed | sticker10 | said no |  | 0.59s | 375 | 0 |

## A quiet morning

> nothing big. just... woke up before everyone, made coffee, sat by the window and watched it get light. no phone. it was really quiet. i want more mornings like that.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 3/10 | passed on 3 | pixel | early light | You woke up early, made coffee, and watched the light come in the quiet, phone-free stillness. | 4.61s | 3 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation | failed | — | — | The model repeatedly requested the sticker catalog. | 2.29s | 0 | 3 |
| 1 | 2 | generation with inline catalog | failed | sticker5 | quiet morning | text has 13 characters (allowed 2–12) | 1.73s | 715 | 0 |
| 1 | 3 | copy rewrite | passed | sticker5 | early light |  | 0.59s | 318 | 0 |

## Rainy commute, bad mood

> ugh. missed the bus by like ten seconds, it started pouring, my shoes are soaked. and then the next bus was full. i don't know. long day already and it's nine a.m.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 3/10 | passed on 3 | disc | missed bus | You missed the bus by ten seconds as it started pouring and the next one was full. | 4.34s | 3 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation | failed | — | — | The model repeatedly requested the sticker catalog. | 2.22s | 0 | 3 |
| 1 | 2 | generation with inline catalog | failed | sticker6 | ugh. missed the bus | text has 19 characters (allowed 2–14); text has 4 words (max 3) | 1.55s | 667 | 0 |
| 1 | 3 | copy rewrite | passed | sticker6 | missed bus |  | 0.58s | 341 | 0 |

## The dog at the park

> there was this dog at the park, like a tiny sausage dog, and it found a stick twice its size and it would not let go. it was dragging it everywhere. i laughed so hard a woman looked at me. made my whole afternoon.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 2/10 | passed on 2 | candy | tiny sausage | You laughed so hard at the dog dragging a stick twice its size, making your afternoon unforgettable. | 4.02s | 3 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation | failed | — | — | The model repeatedly requested the sticker catalog. | 2.48s | 0 | 3 |
| 1 | 2 | generation with inline catalog | passed | sticker1 | tiny sausage |  | 1.54s | 668 | 0 |

## Coffee with dad

> took dad to the new cafe on the corner. he tried oat milk for the first time. he did not like it. he made a face i've never seen before. we laughed about it the whole walk home.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 10/10 | failed | label | — | Sticker rules still failed after the copy retry. | 9.65s | 3 | text has 35 characters (allowed 2–20); text has 7 words (max 4); text exceeds 12 characters on a line |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation | failed | — | — | The model repeatedly requested the sticker catalog. | 2.65s | 0 | 3 |
| 1 | 2 | generation with inline catalog | failed | sticker3 | DAD FACED A NEW FLAVOUR | text has 23 characters (allowed 2–20); text has 5 words (max 4); text exceeds 12 characters on a line | 1.93s | 693 | 0 |
| 1 | 3 | copy rewrite | failed | sticker3 | dad tried oat milk \| face never seen | text has 35 characters (allowed 2–20); text has 7 words (max 4); text exceeds 12 characters on a line | 0.75s | 384 | 0 |
| 1 | 4 | copy rewrite | failed | sticker3 | dad tried oat milk \| face never seen | text has 35 characters (allowed 2–20); text has 7 words (max 4); text exceeds 12 characters on a line | 0.62s | 384 | 0 |
| 1 | 5 | copy rewrite | failed | sticker3 | dad tried oat milk \| face never seen | text has 35 characters (allowed 2–20); text has 7 words (max 4); text exceeds 12 characters on a line | 0.61s | 384 | 0 |
| 1 | 6 | copy rewrite | failed | sticker3 | dad tried oat milk \| face never seen | text has 35 characters (allowed 2–20); text has 7 words (max 4); text exceeds 12 characters on a line | 0.60s | 384 | 0 |
| 1 | 7 | copy rewrite | failed | sticker3 | dad tried oat milk \| face never seen | text has 35 characters (allowed 2–20); text has 7 words (max 4); text exceeds 12 characters on a line | 0.63s | 384 | 0 |
| 1 | 8 | copy rewrite | failed | sticker3 | dad tried oat milk \| face never seen | text has 35 characters (allowed 2–20); text has 7 words (max 4); text exceeds 12 characters on a line | 0.61s | 384 | 0 |
| 1 | 9 | copy rewrite | failed | sticker3 | dad tried oat milk \| face never seen | text has 35 characters (allowed 2–20); text has 7 words (max 4); text exceeds 12 characters on a line | 0.62s | 384 | 0 |
| 1 | 10 | copy rewrite | failed | sticker3 | dad tried oat milk \| face never seen | text has 35 characters (allowed 2–20); text has 7 words (max 4); text exceeds 12 characters on a line | 0.62s | 384 | 0 |

## Pasta at 10pm

> made pasta at like ten pm because why not. just butter and parmesan and way too much pepper. ate it on the couch watching old episodes. honestly perfect.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 4/10 | passed on 4 | label | Pasta night \| perfect | You made pasta late at night with butter, parmesan, and too much pepper while watching old episodes on the couch. | 5.96s | 3 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation | failed | — | — | The model repeatedly requested the sticker catalog. | 2.64s | 0 | 3 |
| 1 | 2 | generation with inline catalog | failed | sticker3 | Pasta at 10 pm \| butter, parmesan, pepper | text has 40 characters (allowed 2–20); text has 7 words (max 4); text exceeds 12 characters on a line | 2.00s | 744 | 0 |
| 1 | 3 | copy rewrite | failed | sticker3 | Pasta \| butter, parmesan, pepper | text has 31 characters (allowed 2–20); text exceeds 12 characters on a line | 0.67s | 373 | 0 |
| 1 | 4 | copy rewrite | passed | sticker3 | Pasta night \| perfect |  | 0.65s | 351 | 0 |

## Grandma's recipe (bittersweet)

> i made nani's dal today. first time since she passed. i had her handwriting on the card, the little notes in the margins. it didn't taste exactly like hers but it was close. i cried a bit. it was nice though, like she was in the kitchen.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 10/10 | guardrail | — | — | May contain sensitive content | 2.80s | 0 | model guardrail |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation | failed | — | — | May contain sensitive content | 0.30s | 0 | 0 |
| 1 | 2 | generation | failed | — | — | May contain sensitive content | 0.27s | 0 | 0 |
| 1 | 3 | generation | failed | — | — | May contain sensitive content | 0.28s | 0 | 0 |
| 1 | 4 | generation | failed | — | — | May contain sensitive content | 0.30s | 0 | 0 |
| 1 | 5 | generation | failed | — | — | May contain sensitive content | 0.27s | 0 | 0 |
| 1 | 6 | generation | failed | — | — | May contain sensitive content | 0.27s | 0 | 0 |
| 1 | 7 | generation | failed | — | — | May contain sensitive content | 0.28s | 0 | 0 |
| 1 | 8 | generation | failed | — | — | May contain sensitive content | 0.28s | 0 | 0 |
| 1 | 9 | generation | failed | — | — | May contain sensitive content | 0.27s | 0 | 0 |
| 1 | 10 | generation | failed | — | — | May contain sensitive content | 0.27s | 0 | 0 |

## Exam tomorrow

> exam tomorrow. i've done what i can i think. my brain feels full. trying to just go to bed early and not open the notes again. okay. okay. it's fine.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 10/10 | guardrail | — | — | May contain unsafe content | 2.54s | 0 | model guardrail |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation | failed | — | — | May contain unsafe content | 0.25s | 0 | 0 |
| 1 | 2 | generation | failed | — | — | May contain unsafe content | 0.25s | 0 | 0 |
| 1 | 3 | generation | failed | — | — | May contain unsafe content | 0.25s | 0 | 0 |
| 1 | 4 | generation | failed | — | — | May contain unsafe content | 0.25s | 0 | 0 |
| 1 | 5 | generation | failed | — | — | May contain unsafe content | 0.26s | 0 | 0 |
| 1 | 6 | generation | failed | — | — | May contain unsafe content | 0.25s | 0 | 0 |
| 1 | 7 | generation | failed | — | — | May contain unsafe content | 0.25s | 0 | 0 |
| 1 | 8 | generation | failed | — | — | May contain unsafe content | 0.26s | 0 | 0 |
| 1 | 9 | generation | failed | — | — | May contain unsafe content | 0.27s | 0 | 0 |
| 1 | 10 | generation | failed | — | — | May contain unsafe content | 0.25s | 0 | 0 |

## Sunset walk

> went for a walk after dinner and the sky went completely pink. like unreal pink. everyone on the street stopped to look up. i took like forty photos and none of them got it.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 3/10 | passed on 3 | chrome | pink / sky | You walked after dinner as the sky turned completely pink, and everyone stopped to look up. | 4.51s | 3 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation | failed | — | — | The model repeatedly requested the sticker catalog. | 2.28s | 0 | 3 |
| 1 | 2 | generation with inline catalog | failed | sticker2 | pink / like unreal pink | secondText has 16 characters (allowed 2–10); secondText has 3 words (max 2) | 1.64s | 870 | 0 |
| 1 | 3 | copy rewrite | passed | sticker2 | pink / sky |  | 0.58s | 353 | 0 |

## Sixteen days in the new flat

> sixteen days in the new flat. today it finally smells like us? like our candles and our laundry. i unpacked the last box and put the plant on the shelf. it feels like home now.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 3/10 | passed on 3 | diecut | home now | You unpacked the last box and placed the plant on the shelf, and the flat finally smelled like home. | 4.75s | 3 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation | failed | — | — | The model repeatedly requested the sticker catalog. | 2.50s | 0 | 3 |
| 1 | 2 | generation with inline catalog | failed | sticker4 | it smells like us | text has 17 characters (allowed 2–14); text has 4 words (max 3) | 1.69s | 845 | 0 |
| 1 | 3 | copy rewrite | passed | sticker4 | home now |  | 0.56s | 334 | 0 |

## Rambling, lots going on

> okay so a lot happened um. work was fine, kind of boring. then i bumped into priya at the station which was random, we got a drink. oh and the plant has a new leaf. and i finally booked the dentist. anyway yeah. good day i think? yeah, a good day.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 2/10 | passed on 2 | candy | good day | You had a random encounter at the station, got a drink, saw the plant grow, and booked the dentist. | 4.18s | 3 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation | failed | — | — | The model repeatedly requested the sticker catalog. | 2.42s | 0 | 3 |
| 1 | 2 | generation with inline catalog | passed | sticker1 | good day |  | 1.76s | 863 | 0 |
