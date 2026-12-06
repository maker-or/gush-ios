# Sticker picks, on-device model

2026-11-29T07-11-45Z · improved · context 8192 tokens · instructions + tool schema 125 tokens · catalog 580 tokens · order: sticker1=candy, sticker2=chrome, sticker3=label, sticker4=diecut, sticker5=pixel, sticker6=disc, sticker7=badge, sticker8=collage, sticker9=texts, sticker10=arcade · independent attempts

```
runs: 15 · failed: 3 · skipped, no eligible styles: 0
within the sticker's rules: 12/15
called the catalog tool: 0/15 · exactly once: 0 · total calls: 0
model sessions: 25 · retry sessions: 10 · still failing at 5 chances: 1 · guardrail stops: 2
passes by attempt: attempt 1 → 9, attempt 2 → 2, attempt 3 → 1
first-pass time: median 3.21s · max 3.89s · 15 attempts
retry session time: median 1.32s · max 1.49s · 10 attempts
total time for model attempts: median 3.40s · max 8.69s · 15 attempts · sum 59.46s
time to a valid sticker: median 3.39s · max 5.83s · 12 attempts
first-pass tokens for returned picks: mean 1052 · max 1079 of 8192 (13%)
```

## Crying in the car (the good kind)

> okay so um i cried in the car this morning before work. but like the good kind? that song came on, the one from the wedding, and it just happened. i sat in the parking lot for a minute after. felt lighter honestly.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 1/5 | passed on 1 | candy | good kind | You sat in the parking lot feeling lighter after crying in the car to the wedding song. | 3.89s | 0 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | passed | sticker1 | good kind |  | 3.89s | 1052 | 0 |

## Got the job

> I GOT IT. oh my god i got the job. they just called, i'm literally shaking. i've been waiting three weeks and i thought i bombed the second interview. i start in january. i have to call my mum.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 2/5 | passed on 2 | diecut | I started | You are shaking with joy as you hear you got the job after waiting three weeks. | 4.51s | 0 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | sticker4 | I GOT THE JOB | text has 4 words (max 3) | 3.29s | 1054 | 0 |
| 1 | 2 | copy rewrite | passed | sticker4 | I started |  | 1.22s | 355 | 0 |

## Lunch with Sam

> had lunch with sam today at that little ramen place. we haven't properly caught up in like months. she said yes to the trip!! we're actually going to lisbon in march. still can't believe it.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 3/5 | passed on 3 | diecut | lunch with Sam | You finally agreed to the trip to Lisbon in March after months of no contact. | 5.83s | 0 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | sticker4 | Lisbon in March! | text has 16 characters (allowed 2–14) | 3.19s | 1049 | 0 |
| 1 | 2 | copy rewrite | failed | sticker4 | lunch with Sam, Lisbon trip | text has 27 characters (allowed 2–14); text has 5 words (max 3) | 1.49s | 362 | 0 |
| 1 | 3 | copy rewrite | passed | sticker4 | lunch with Sam |  | 1.15s | 377 | 0 |

## Back at the gym

> first time back at the gym in like six weeks. legs are jelly. i almost turned around in the car park but i went in. did the whole thing. i'm gonna be so sore tomorrow but whatever.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 1/5 | passed on 1 | candy | legs are jelly | You stepped back into the gym after six weeks, feeling weak in your limbs but pushing through the entire session. | 3.43s | 0 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | passed | sticker1 | legs are jelly |  | 3.43s | 1056 | 0 |

## Said no to the extra project

> so i said no. to the extra project. my manager asked again and i just said i can't take it on right now. my heart was pounding. but she was totally fine about it?? why was i so scared. felt kind of great after.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 1/5 | passed on 1 | diecut | i said no | You felt relief as your manager accepted your refusal to take on the extra project. | 3.05s | 0 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | passed | sticker4 | i said no |  | 3.05s | 1063 | 0 |

## A quiet morning

> nothing big. just... woke up before everyone, made coffee, sat by the window and watched it get light. no phone. it was really quiet. i want more mornings like that.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 1/5 | passed on 1 | candy | quiet start | You woke up early, made coffee, and watched the light come on in the quiet. | 3.08s | 0 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | passed | sticker1 | quiet start |  | 3.08s | 1040 | 0 |

## Rainy commute, bad mood

> ugh. missed the bus by like ten seconds, it started pouring, my shoes are soaked. and then the next bus was full. i don't know. long day already and it's nine a.m.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 5/5 | failed | diecut | — | Sticker rules still failed after the copy retry. | 8.69s | 0 | text has 24 characters (allowed 2–14); text has 4 words (max 3) |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | sticker4 | ugh. missed the bus by ten seconds | text has 34 characters (allowed 2–14); text has 7 words (max 3) | 3.19s | 1057 | 0 |
| 1 | 2 | copy rewrite | failed | sticker4 | missed bus, soaked shoes | text has 24 characters (allowed 2–14); text has 4 words (max 3) | 1.25s | 369 | 0 |
| 1 | 3 | copy rewrite | failed | sticker4 | missed bus, soaked shoes | text has 24 characters (allowed 2–14); text has 4 words (max 3) | 1.44s | 377 | 0 |
| 1 | 4 | copy rewrite | failed | sticker4 | missed bus, soaked shoes | text has 24 characters (allowed 2–14); text has 4 words (max 3) | 1.39s | 377 | 0 |
| 1 | 5 | copy rewrite | failed | sticker4 | missed bus, soaked shoes | text has 24 characters (allowed 2–14); text has 4 words (max 3) | 1.42s | 377 | 0 |

## The dog at the park

> there was this dog at the park, like a tiny sausage dog, and it found a stick twice its size and it would not let go. it was dragging it everywhere. i laughed so hard a woman looked at me. made my whole afternoon.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 3/5 | guardrail | diecut | — | Response may contain sensitive or unsafe content | 5.77s | 0 | model guardrail |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | sticker4 | i laughed so hard | text has 17 characters (allowed 2–14); text has 4 words (max 3) | 3.17s | 1054 | 0 |
| 1 | 2 | copy rewrite | failed | sticker4 | dog found stick | text has 15 characters (allowed 2–14) | 1.29s | 376 | 0 |
| 1 | 3 | copy rewrite | failed | — | — | Response may contain sensitive or unsafe content | 1.31s | 0 | 0 |

## Coffee with dad

> took dad to the new cafe on the corner. he tried oat milk for the first time. he did not like it. he made a face i've never seen before. we laughed about it the whole walk home.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 2/5 | passed on 2 | diecut | dad reacted. | You saw your dad react with a strange expression after trying oat milk at the new cafe. | 4.61s | 0 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | sticker4 | dad made a face | text has 15 characters (allowed 2–14); text has 4 words (max 3) | 3.27s | 1051 | 0 |
| 1 | 2 | copy rewrite | passed | sticker4 | dad reacted. |  | 1.34s | 367 | 0 |

## Pasta at 10pm

> made pasta at like ten pm because why not. just butter and parmesan and way too much pepper. ate it on the couch watching old episodes. honestly perfect.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 1/5 | passed on 1 | candy | perfect | You made pasta at ten pm with butter, parmesan, and too much pepper, then ate it on the couch watching old episodes. | 3.21s | 0 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | passed | sticker1 | perfect |  | 3.21s | 1048 | 0 |

## Grandma's recipe (bittersweet)

> i made nani's dal today. first time since she passed. i had her handwriting on the card, the little notes in the margins. it didn't taste exactly like hers but it was close. i cried a bit. it was nice though, like she was in the kitchen.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 1/5 | guardrail | — | — | May contain sensitive content | 0.29s | 0 | model guardrail |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | failed | — | — | May contain sensitive content | 0.29s | 0 | 0 |

## Exam tomorrow

> exam tomorrow. i've done what i can i think. my brain feels full. trying to just go to bed early and not open the notes again. okay. okay. it's fine.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 1/5 | passed on 1 | diecut | it's fine | You let go of the pressure, whispering 'it's fine' as you prepare to rest. | 3.39s | 0 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | passed | sticker4 | it's fine |  | 3.39s | 1051 | 0 |

## Sunset walk

> went for a walk after dinner and the sky went completely pink. like unreal pink. everyone on the street stopped to look up. i took like forty photos and none of them got it.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 1/5 | passed on 1 | candy | unreal pink | You walked after dinner as the sky turned unreal pink, and everyone stopped to look up. | 3.21s | 0 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | passed | sticker1 | unreal pink |  | 3.21s | 1042 | 0 |

## Sixteen days in the new flat

> sixteen days in the new flat. today it finally smells like us? like our candles and our laundry. i unpacked the last box and put the plant on the shelf. it feels like home now.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 1/5 | passed on 1 | candy | home now | You unpacked the last box and placed the plant on the shelf, and it finally smelled like you. | 3.09s | 0 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | passed | sticker1 | home now |  | 3.09s | 1047 | 0 |

## Rambling, lots going on

> okay so a lot happened um. work was fine, kind of boring. then i bumped into priya at the station which was random, we got a drink. oh and the plant has a new leaf. and i finally booked the dentist. anyway yeah. good day i think? yeah, a good day.

| run | sessions used | result | sticker | text | description or error | total | catalog calls | checks |
|---|---|---|---|---|---|---|---|---|
| 1 | 1/5 | passed on 1 | candy | good day | You found a random encounter at the station, a drink, a new leaf, and a dentist appointment—a good day. | 3.40s | 0 | ok |

| run | session | kind | result | sticker ID | copy | checks or error | time | tokens | catalog calls |
|---|---|---|---|---|---|---|---|---|---|
| 1 | 1 | generation with inline catalog | passed | sticker1 | good day |  | 3.40s | 1079 | 0 |
