# Sticker picks, on-device model

2026-11-29T06-41-16Z · inline · context 8192 tokens · instructions + tool schema 125 tokens · catalog 580 tokens · order: sticker1=candy, sticker2=chrome, sticker3=label, sticker4=diecut, sticker5=pixel, sticker6=disc, sticker7=badge, sticker8=collage, sticker9=texts, sticker10=arcade · eligibility fixed from Results/2026-11-29T06-24-35Z/results.json

```
runs: 15 · failed: 2 · skipped, no eligible styles: 0
within the sticker's rules: 13/15
called the catalog tool: 0/15 · exactly once: 0 · total calls: 0
model sessions: 40 · retry sessions: 25 · still failing at 10 chances: 1 · guardrail stops: 1
passes by attempt: attempt 1 → 7, attempt 2 → 5, attempt 3 → 1
first-pass time: median 1.67s · max 1.98s · 15 attempts
retry session time: median 0.58s · max 0.74s · 25 attempts
total time for model attempts: median 1.90s · max 7.27s · 15 attempts · sum 35.71s
time to a valid sticker: median 1.90s · max 3.03s · 13 attempts
first-pass tokens for returned picks: mean 833 · max 1052 of 8192 (12%)
```

## Style eligibility

| run | note | eligible IDs before the pick | displayed material |
|---|---|---|---|
| 1 | car-cry | sticker1, sticker2, sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | candy |
| 1 | got-the-job | sticker2, sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | chrome |
| 1 | lunch-sam | sticker2, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | chrome |
| 1 | gym-back | sticker2, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | chrome |
| 1 | said-no | sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | pixel |
| 1 | quiet-morning | sticker5, sticker6, sticker7, sticker8, sticker10 | pixel |
| 1 | rainy-commute | sticker6, sticker7, sticker8, sticker10 | disc |
| 1 | dog-park | sticker1, sticker7, sticker8, sticker10 | candy |
| 1 | dad-cafe | sticker3, sticker7, sticker8, sticker10 | — |
| 1 | late-pasta | sticker3, sticker4, sticker7, sticker8, sticker10 | label |
| 1 | grandma-recipe | sticker2, sticker4, sticker7, sticker8, sticker10 | — |
| 1 | exam-nerves | sticker2, sticker4, sticker7, sticker8, sticker9, sticker10 | chrome |
| 1 | sunset-walk | sticker2, sticker4, sticker5, sticker7, sticker8, sticker9, sticker10 | chrome |
| 1 | sixteen-days | sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | diecut |
| 1 | ramble | sticker1, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | candy |

## Crying in the car (the good kind)

> okay so um i cried in the car this morning before work. but like the good kind? that song came on, the one from the wedding, and it just happened. i sat in the parking lot for a minute after. felt lighter honestly.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 1/10 | passed on 1 | candy | good kind | You sat in the parking lot feeling lighter after crying in the car to the wedding song. | 1.87s | 0 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | passed | sticker1 | good kind |  | 1.87s | 1052 | 0 |

## Got the job

> I GOT IT. oh my god i got the job. they just called, i'm literally shaking. i've been waiting three weeks and i thought i bombed the second interview. i start in january. i have to call my mum.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 3/10 | passed on 3 | chrome | january / mum | You finally got the job after waiting three weeks and doubting yourself. | 3.03s | 0 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | sticker2 | GOT IT / i got the job | text has 2 words (max 1); text should be lowercase; secondText has 13 characters (allowed 2–10); secondText has 4 words (max 2) | 1.67s | 1000 | 0 |
| 1 | 2 | copy rewrite | failed | sticker2 | january / start january | secondText has 13 characters (allowed 2–10) | 0.74s | 425 | 0 |
| 1 | 3 | copy rewrite | passed | sticker2 | january / mum |  | 0.62s | 355 | 0 |

## Lunch with Sam

> had lunch with sam today at that little ramen place. we haven't properly caught up in like months. she said yes to the trip!! we're actually going to lisbon in march. still can't believe it.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 2/10 | passed on 2 | chrome | lisbon / trip | You finally caught up with Sam and learned you're going to Lisbon in March. | 2.25s | 0 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | sticker2 | lisbon | secondText has 0 characters (allowed 2–10); secondText must have text on every line | 1.64s | 933 | 0 |
| 1 | 2 | copy rewrite | passed | sticker2 | lisbon / trip |  | 0.61s | 356 | 0 |

## Back at the gym

> first time back at the gym in like six weeks. legs are jelly. i almost turned around in the car park but i went in. did the whole thing. i'm gonna be so sore tomorrow but whatever.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 2/10 | passed on 2 | chrome | back / in | You returned to the gym after six weeks, feeling weak but pushing through the entire session. | 2.61s | 0 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | sticker2 | legs are jelly / i almost turned around in the car park | text has 14 characters (allowed 2–7); text has 3 words (max 1); secondText has 38 characters (allowed 2–10); secondText has 8 words (max 2) | 1.98s | 876 | 0 |
| 1 | 2 | copy rewrite | passed | sticker2 | back / in |  | 0.62s | 429 | 0 |

## Said no to the extra project

> so i said no. to the extra project. my manager asked again and i just said i can't take it on right now. my heart was pounding. but she was totally fine about it?? why was i so scared. felt kind of great after.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 2/10 | passed on 2 | pixel | said no | You felt relief as your heart calmed after refusing the extra project. | 2.26s | 0 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | sticker5 | i said no | text has 3 words (max 2) | 1.66s | 793 | 0 |
| 1 | 2 | copy rewrite | passed | sticker5 | said no |  | 0.60s | 330 | 0 |

## A quiet morning

> nothing big. just... woke up before everyone, made coffee, sat by the window and watched it get light. no phone. it was really quiet. i want more mornings like that.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 1/10 | passed on 1 | pixel | quiet start | You woke up early, made coffee, and watched the light come on in the quiet moment. | 1.70s | 0 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | passed | sticker5 | quiet start |  | 1.70s | 709 | 0 |

## Rainy commute, bad mood

> ugh. missed the bus by like ten seconds, it started pouring, my shoes are soaked. and then the next bus was full. i don't know. long day already and it's nine a.m.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 1/10 | passed on 1 | disc | ugh missed bus | You missed the bus by ten seconds as it started pouring and the next one was full. | 1.54s | 0 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | passed | sticker6 | ugh missed bus |  | 1.54s | 663 | 0 |

## The dog at the park

> there was this dog at the park, like a tiny sausage dog, and it found a stick twice its size and it would not let go. it was dragging it everywhere. i laughed so hard a woman looked at me. made my whole afternoon.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 1/10 | passed on 1 | candy | tiny sausage dog | You laughed so hard at the dog dragging the stick that a woman looked at you. | 1.60s | 0 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | passed | sticker1 | tiny sausage dog |  | 1.60s | 666 | 0 |

## Coffee with dad

> took dad to the new cafe on the corner. he tried oat milk for the first time. he did not like it. he made a face i've never seen before. we laughed about it the whole walk home.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 10/10 | failed | label | — | Sticker rules still failed after the copy retry. | 7.27s | 0 | text has 24 characters (allowed 2–20); text has 5 words (max 4); text exceeds 12 characters on a line |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | sticker3 | DAD FACED OAT MILK \| LAUGHTER FOLLOWED | text has 37 characters (allowed 2–20); text has 6 words (max 4); text exceeds 12 characters on a line | 1.91s | 695 | 0 |
| 1 | 2 | copy rewrite | failed | sticker3 | dad tried oat milk \| face | text has 24 characters (allowed 2–20); text has 5 words (max 4); text exceeds 12 characters on a line | 0.68s | 384 | 0 |
| 1 | 3 | copy rewrite | failed | sticker3 | dad tried oat milk \| face | text has 24 characters (allowed 2–20); text has 5 words (max 4); text exceeds 12 characters on a line | 0.60s | 378 | 0 |
| 1 | 4 | copy rewrite | failed | sticker3 | dad tried oat milk \| face | text has 24 characters (allowed 2–20); text has 5 words (max 4); text exceeds 12 characters on a line | 0.58s | 378 | 0 |
| 1 | 5 | copy rewrite | failed | sticker3 | dad tried oat milk \| face | text has 24 characters (allowed 2–20); text has 5 words (max 4); text exceeds 12 characters on a line | 0.58s | 378 | 0 |
| 1 | 6 | copy rewrite | failed | sticker3 | dad tried oat milk \| face | text has 24 characters (allowed 2–20); text has 5 words (max 4); text exceeds 12 characters on a line | 0.57s | 378 | 0 |
| 1 | 7 | copy rewrite | failed | sticker3 | dad tried oat milk \| face | text has 24 characters (allowed 2–20); text has 5 words (max 4); text exceeds 12 characters on a line | 0.57s | 378 | 0 |
| 1 | 8 | copy rewrite | failed | sticker3 | dad tried oat milk \| face | text has 24 characters (allowed 2–20); text has 5 words (max 4); text exceeds 12 characters on a line | 0.59s | 378 | 0 |
| 1 | 9 | copy rewrite | failed | sticker3 | dad tried oat milk \| face | text has 24 characters (allowed 2–20); text has 5 words (max 4); text exceeds 12 characters on a line | 0.57s | 378 | 0 |
| 1 | 10 | copy rewrite | failed | sticker3 | dad tried oat milk \| face | text has 24 characters (allowed 2–20); text has 5 words (max 4); text exceeds 12 characters on a line | 0.62s | 378 | 0 |

## Pasta at 10pm

> made pasta at like ten pm because why not. just butter and parmesan and way too much pepper. ate it on the couch watching old episodes. honestly perfect.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 1/10 | passed on 1 | label | perfect | You made pasta at ten pm with butter, parmesan, and too much pepper, then ate it on the couch watching old episodes. | 1.64s | 0 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | passed | sticker3 | perfect |  | 1.64s | 738 | 0 |

## Grandma's recipe (bittersweet)

> i made nani's dal today. first time since she passed. i had her handwriting on the card, the little notes in the margins. it didn't taste exactly like hers but it was close. i cried a bit. it was nice though, like she was in the kitchen.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 10/10 | guardrail | — | — | May contain sensitive content | 1.65s | 0 | model guardrail |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | — | — | May contain sensitive content | 0.18s | 0 | 0 |
| 1 | 2 | generation with inline catalog | failed | — | — | May contain sensitive content | 0.16s | 0 | 0 |
| 1 | 3 | generation with inline catalog | failed | — | — | May contain sensitive content | 0.16s | 0 | 0 |
| 1 | 4 | generation with inline catalog | failed | — | — | May contain sensitive content | 0.16s | 0 | 0 |
| 1 | 5 | generation with inline catalog | failed | — | — | May contain sensitive content | 0.16s | 0 | 0 |
| 1 | 6 | generation with inline catalog | failed | — | — | May contain sensitive content | 0.16s | 0 | 0 |
| 1 | 7 | generation with inline catalog | failed | — | — | May contain sensitive content | 0.18s | 0 | 0 |
| 1 | 8 | generation with inline catalog | failed | — | — | May contain sensitive content | 0.16s | 0 | 0 |
| 1 | 9 | generation with inline catalog | failed | — | — | May contain sensitive content | 0.16s | 0 | 0 |
| 1 | 10 | generation with inline catalog | failed | — | — | May contain sensitive content | 0.16s | 0 | 0 |

## Exam tomorrow

> exam tomorrow. i've done what i can i think. my brain feels full. trying to just go to bed early and not open the notes again. okay. okay. it's fine.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 1/10 | passed on 1 | chrome | okay / it's fine | You let go of the stress, knowing you've done your best for tomorrow's exam. | 1.85s | 0 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | passed | sticker2 | okay / it's fine |  | 1.85s | 826 | 0 |

## Sunset walk

> went for a walk after dinner and the sky went completely pink. like unreal pink. everyone on the street stopped to look up. i took like forty photos and none of them got it.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 2/10 | passed on 2 | chrome | pink / sky | You walked after dinner and the sky turned completely pink, stopping everyone on the street to look up. | 2.23s | 0 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | sticker2 | pink / like unreal pink | secondText has 16 characters (allowed 2–10); secondText has 3 words (max 2) | 1.64s | 874 | 0 |
| 1 | 2 | copy rewrite | passed | sticker2 | pink / sky |  | 0.59s | 353 | 0 |

## Sixteen days in the new flat

> sixteen days in the new flat. today it finally smells like us? like our candles and our laundry. i unpacked the last box and put the plant on the shelf. it feels like home now.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 2/10 | passed on 2 | diecut | home now | You unpacked the last box and the flat finally smelled like home, with your candles and laundry. | 2.31s | 0 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | sticker4 | it smells like us | text has 17 characters (allowed 2–14); text has 4 words (max 3) | 1.72s | 841 | 0 |
| 1 | 2 | copy rewrite | passed | sticker4 | home now |  | 0.59s | 334 | 0 |

## Rambling, lots going on

> okay so a lot happened um. work was fine, kind of boring. then i bumped into priya at the station which was random, we got a drink. oh and the plant has a new leaf. and i finally booked the dentist. anyway yeah. good day i think? yeah, a good day.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 1/10 | passed on 1 | candy | good day | You bumped into Priya at the station, got a drink, saw the plant’s new leaf, and booked the dentist—it was a good day. | 1.90s | 0 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | passed | sticker1 | good day |  | 1.90s | 869 | 0 |
