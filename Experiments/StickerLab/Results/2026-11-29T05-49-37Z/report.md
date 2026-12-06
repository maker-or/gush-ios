# Sticker picks, on-device model

2026-11-29T05-49-37Z · context 8192 tokens · instructions + tool schemas 489 tokens · catalog 580 tokens · order: sticker1=candy, sticker2=chrome, sticker3=label, sticker4=diecut, sticker5=pixel, sticker6=disc, sticker7=badge, sticker8=collage, sticker9=texts, sticker10=arcade · rolling seven-day history, 1 attempts per simulated day

```
runs: 15 · failed: 12 · skipped, no eligible styles: 0
within the sticker's rules: 2/15
called the catalog tool: 14/15 · exactly once: 14 · kept calling, tool taken away: 0
called the requirements tool: 14/15 · total calls: 70 · finished without the tool: 14
word-limit retries: 12 · recovered: 2 · failed after retry: 10
first-pass time (includes any catalog fallback): median 15.12s · max 46.20s · 15 attempts
retry time alone: median 0.68s · max 1.21s · 12 attempts
total time for retried attempts: median 15.74s · max 30.16s · 12 attempts
total time for model attempts: median 15.89s · max 46.20s · 15 attempts · sum 285.41s
first-pass tokens for returned picks: mean 568 · max 587 of 8192 (7%)
```

## Daily style availability

| day | note | eligible IDs before the pick | displayed material |
|---|---|---|---|
| 1 | car-cry | sticker1, sticker2, sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | — |
| 2 | got-the-job | sticker1, sticker2, sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | — |
| 3 | lunch-sam | sticker1, sticker2, sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | — |
| 4 | gym-back | sticker1, sticker2, sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | — |
| 5 | said-no | sticker1, sticker2, sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | — |
| 6 | quiet-morning | sticker1, sticker2, sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | candy |
| 7 | rainy-commute | sticker2, sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | — |
| 8 | dog-park | sticker2, sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | chrome |
| 9 | dad-cafe | sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | — |
| 10 | late-pasta | sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | — |
| 11 | grandma-recipe | sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | — |
| 12 | exam-nerves | sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | — |
| 13 | sunset-walk | sticker1, sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | — |
| 14 | sixteen-days | sticker1, sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | — |
| 15 | ramble | sticker1, sticker2, sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | — |

## Crying in the car (the good kind)

> okay so um i cried in the car this morning before work. but like the good kind? that song came on, the one from the wedding, and it just happened. i sat in the parking lot for a minute after. felt lighter honestly.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | catalog calls | requirements calls | checks |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | — | — | Sticker rules still failed after the word-limit retry. | 15.52s | 0.65s | 16.17s | 613 (7%) | 1 | 5, taken away | text has 31 characters (allowed 2–20); text has 6 words (max 3) |

## Got the job

> I GOT IT. oh my god i got the job. they just called, i'm literally shaking. i've been waiting three weeks and i thought i bombed the second interview. i start in january. i have to call my mum.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | catalog calls | requirements calls | checks |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | — | — | Sticker rules still failed after the word-limit retry. | 16.28s | 0.65s | 16.93s | 641 (7%) | 1 | 5, taken away | text has 31 characters (allowed 2–20); text has 6 words (max 4); text exceeds 12 characters on a line |

## Lunch with Sam

> had lunch with sam today at that little ramen place. we haven't properly caught up in like months. she said yes to the trip!! we're actually going to lisbon in march. still can't believe it.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | catalog calls | requirements calls | checks |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | — | — | Sticker rules still failed after the word-limit retry. | 15.12s | 0.76s | 15.89s | 633 (7%) | 1 | 5, taken away | text has 24 characters (allowed 2–20); text has 5 words (max 4); text exceeds 12 characters on a line |

## Back at the gym

> first time back at the gym in like six weeks. legs are jelly. i almost turned around in the car park but i went in. did the whole thing. i'm gonna be so sore tomorrow but whatever.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | catalog calls | requirements calls | checks |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | — | — | Sticker rules still failed after the word-limit retry. | 14.88s | 0.71s | 15.58s | 620 (7%) | 1 | 5, taken away | text has 26 characters (allowed 2–20); text has 5 words (max 4); text exceeds 12 characters on a line |

## Said no to the extra project

> so i said no. to the extra project. my manager asked again and i just said i can't take it on right now. my heart was pounding. but she was totally fine about it?? why was i so scared. felt kind of great after.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | catalog calls | requirements calls | checks |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | — | — | Sticker rules still failed after the word-limit retry. | 10.78s | 0.62s | 11.40s | 555 (6%) | 1 | 5, taken away | text exceeds 12 characters on a line |

## A quiet morning

> nothing big. just... woke up before everyone, made coffee, sat by the window and watched it get light. no phone. it was really quiet. i want more mornings like that.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | catalog calls | requirements calls | checks |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker1 (candy) | quiet morning | You woke up early, made coffee, sat by the window, and watched the light come on—quiet and peaceful, with no phone. | 13.47s | 0.56s | 14.03s | 587 (7%) | 1 | 5, taken away | ok |

## Rainy commute, bad mood

> ugh. missed the bus by like ten seconds, it started pouring, my shoes are soaked. and then the next bus was full. i don't know. long day already and it's nine a.m.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | catalog calls | requirements calls | checks |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | — | — | Sticker rules still failed after the word-limit retry. | 18.22s | 0.52s | 18.75s | 685 (8%) | 1 | 5, taken away | secondText has 15 characters (allowed 2–10); secondText has 3 words (max 2) |

## The dog at the park

> there was this dog at the park, like a tiny sausage dog, and it found a stick twice its size and it would not let go. it was dragging it everywhere. i laughed so hard a woman looked at me. made my whole afternoon.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | catalog calls | requirements calls | checks |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker2 (chrome) | dog / so small | You saw the tiny sausage dog dragging a stick twice its size, laughing as a woman looked at you and your afternoon became unforgettable. | 11.28s | 0.50s | 11.78s | 582 (7%) | 1 | 5, taken away | ok |

## Coffee with dad

> took dad to the new cafe on the corner. he tried oat milk for the first time. he did not like it. he made a face i've never seen before. we laughed about it the whole walk home.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | catalog calls | requirements calls | checks |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | — | — | Sticker rules still failed after the word-limit retry. | 11.36s | 0.78s | 12.14s | 556 (6%) | 1 | 5, taken away | text exceeds 12 characters on a line |

## Pasta at 10pm

> made pasta at like ten pm because why not. just butter and parmesan and way too much pepper. ate it on the couch watching old episodes. honestly perfect.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | catalog calls | requirements calls | checks |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | — | — | Sticker rules still failed after the word-limit retry. | 14.15s | 0.92s | 15.07s | 543 (6%) | 1 | 5, taken away | text has 22 characters (allowed 2–20); text exceeds 12 characters on a line |

## Grandma's recipe (bittersweet)

> i made nani's dal today. first time since she passed. i had her handwriting on the card, the little notes in the margins. it didn't taste exactly like hers but it was close. i cried a bit. it was nice though, like she was in the kitchen.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | catalog calls | requirements calls | checks |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | — | — | May contain sensitive content | 33.71s | — | 33.71s | — | 1 | 5, taken away | failed |

## Exam tomorrow

> exam tomorrow. i've done what i can i think. my brain feels full. trying to just go to bed early and not open the notes again. okay. okay. it's fine.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | catalog calls | requirements calls | checks |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | — | — | May contain unsafe content | 1.82s | — | 1.82s | — | 0 | 0 | failed |

## Sunset walk

> went for a walk after dinner and the sky went completely pink. like unreal pink. everyone on the street stopped to look up. i took like forty photos and none of them got it.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | catalog calls | requirements calls | checks |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker3 (label) | walk pink sky unreal | You walked after dinner as the sky turned unreal pink, and everyone stopped to look up. | 46.20s | — | 46.20s | 537 (6%) | 1 | 5, taken away | text exceeds 12 characters on a line |

## Sixteen days in the new flat

> sixteen days in the new flat. today it finally smells like us? like our candles and our laundry. i unpacked the last box and put the plant on the shelf. it feels like home now.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | catalog calls | requirements calls | checks |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | — | — | Sticker rules still failed after the word-limit retry. | 24.74s | 1.03s | 25.78s | 584 (7%) | 1 | 5, taken away | text has 4 words (max 3) |

## Rambling, lots going on

> okay so a lot happened um. work was fine, kind of boring. then i bumped into priya at the station which was random, we got a drink. oh and the plant has a new leaf. and i finally booked the dentist. anyway yeah. good day i think? yeah, a good day.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | catalog calls | requirements calls | checks |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | — | — | Sticker rules still failed after the word-limit retry. | 28.94s | 1.21s | 30.16s | 674 (8%) | 1 | 5, taken away | text has 22 characters (allowed 2–20) |

## Word-limit retries

| scenario | run | first text | first checks | retry text | outcome |
|---|---|---|---|---|---|
| car-cry | 1 | i cried in the car this morning before work. but like the good kind? that song came on, the one from the wedding, and it just happened. i sat in the parking lot for a minute after. felt lighter honestly. | text has 203 characters (allowed 2–20); text has 40 words (max 3) | cried in car, song from wedding | text has 31 characters (allowed 2–20); text has 6 words (max 3) |
| got-the-job | 1 | I GOT IT. i got the job. they just called, i'm literally shaking. i've been waiting three weeks and i thought i bombed the second interview. i start in january. i have to call my mum. | text has 183 characters (allowed 2–20); text has 36 words (max 4); text exceeds 12 characters on a line | Got the job! \| Start in January. | text has 31 characters (allowed 2–20); text has 6 words (max 4); text exceeds 12 characters on a line |
| lunch-sam | 1 | had lunch with sam today at that little ramen place. we haven't properly caught up in like months. she said yes. we're actually going to lisbon in march. still can't believe it. | text has 177 characters (allowed 2–20); text has 32 words (max 4); text exceeds 12 characters on a line | had lunch with sam today | text has 24 characters (allowed 2–20); text has 5 words (max 4); text exceeds 12 characters on a line |
| gym-back | 1 | first return gym after six weeks. legs are jelly. i almost turned around in the car park but i went in. did the whole thing. i'm gonna be so sore tomorrow but whatever. | text has 168 characters (allowed 2–20); text has 33 words (max 4); text exceeds 12 characters on a line | first gym back, legs jelly | text has 26 characters (allowed 2–20); text has 5 words (max 4); text exceeds 12 characters on a line |
| said-no | 1 | i said no \| the pressure was real | text has 32 characters (allowed 2–20); text has 7 words (max 4); text exceeds 12 characters on a line | no \| pressure real | text exceeds 12 characters on a line |
| quiet-morning | 1 | nothing big. just woke up. made coffee. sat by the window. watched it get light. no phone. it was really quiet. i want more mornings like that. | text has 143 characters (allowed 2–20); text has 27 words (max 3) | quiet morning | recovered |
| rainy-commute | 1 | ugh / ugh missed the bus by ten. it started pouring. my shoes are soaked. and then the next bus was full. i don't know. long day already and it's nine a.m. | secondText has 149 characters (allowed 2–10); secondText has 30 words (max 2) | ugh / ugh missed bus. | secondText has 15 characters (allowed 2–10); secondText has 3 words (max 2) |
| dog-park | 1 | tiny sausage dog found stick / so small | text has 28 characters (allowed 2–7); text has 5 words (max 1) | dog / so small | recovered |
| dad-cafe | 1 | dad’s face: strange \| oat milk face | text has 34 characters (allowed 2–20); text has 6 words (max 4); text exceeds 12 characters on a line | dad's face: odd | text exceeds 12 characters on a line |
| late-pasta | 1 | pasta ten pm \| butter parmesan | text has 29 characters (allowed 2–20); text has 5 words (max 4); text exceeds 12 characters on a line | pasta \| butter parmesan | text has 22 characters (allowed 2–20); text exceeds 12 characters on a line |
| sixteen-days | 1 | it finally smells like us? like our candles and our laundry. i unpacked the last box and put the plant on the shelf. it feels like home now | text has 139 characters (allowed 2–20); text has 28 words (max 3) | it smells like home | text has 4 words (max 3) |
| ramble | 1 | okay so a lot happened work was fine kind of boring then i bumped into priya at the station which was random we got a drink oh and the plant has a new leaf and i finally booked the dentist anyway yeah good day i think? yeah a good day | text has 234 characters (allowed 2–20); text has 50 words (max 4); text exceeds 12 characters on a line | work fine \| random meet | text has 22 characters (allowed 2–20) |
