# Sticker picks, on-device model

2026-11-29T06-08-03Z · context 8192 tokens · instructions + tool schemas 489 tokens · catalog 580 tokens · order: sticker1=candy, sticker2=chrome, sticker3=label, sticker4=diecut, sticker5=pixel, sticker6=disc, sticker7=badge, sticker8=collage, sticker9=texts, sticker10=arcade · rolling seven-day history, 1 attempts per simulated day

```
runs: 15 · failed: 10 · skipped, no eligible styles: 0
within the sticker's rules: 5/15
called the catalog tool: 14/15 · exactly once: 14 · kept calling, tool taken away: 0
called the requirements tool: 14/15 · total calls: 70 · finished without the tool: 14
fresh-session copy retries: 13 · recovered: 5 · failed after retry: 8
first-pass time (includes any catalog fallback): median 31.15s · max 181.50s · 15 attempts
retry time alone: median 1.98s · max 4.04s · 13 attempts
total time for retried attempts: median 32.94s · max 184.10s · 13 attempts
total time for model attempts: median 32.94s · max 184.10s · 15 attempts · sum 609.89s
first-pass tokens for returned picks: mean 580 · max 691 of 8192 (8%)
```

## Daily style availability

| day | note | eligible IDs before the pick | displayed material |
|---|---|---|---|
| 1 | car-cry | sticker1, sticker2, sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | — |
| 2 | got-the-job | sticker1, sticker2, sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | — |
| 3 | lunch-sam | sticker1, sticker2, sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | — |
| 4 | gym-back | sticker1, sticker2, sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | — |
| 5 | said-no | sticker1, sticker2, sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | candy |
| 6 | quiet-morning | sticker2, sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | chrome |
| 7 | rainy-commute | sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | — |
| 8 | dog-park | sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | — |
| 9 | dad-cafe | sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | — |
| 10 | late-pasta | sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | — |
| 11 | grandma-recipe | sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | — |
| 12 | exam-nerves | sticker1, sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | — |
| 13 | sunset-walk | sticker1, sticker2, sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | candy |
| 14 | sixteen-days | sticker2, sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | chrome |
| 15 | ramble | sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10 | label |

## Crying in the car (the good kind)

> okay so um i cried in the car this morning before work. but like the good kind? that song came on, the one from the wedding, and it just happened. i sat in the parking lot for a minute after. felt lighter honestly.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | catalog calls | requirements calls | checks |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | — | — | Sticker rules still failed after the copy retry. | 12.40s | 0.74s | 13.14s | 561 (6%) | 1 | 5, taken away | text has 23 characters (allowed 2–20) |

## Got the job

> I GOT IT. oh my god i got the job. they just called, i'm literally shaking. i've been waiting three weeks and i thought i bombed the second interview. i start in january. i have to call my mum.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | catalog calls | requirements calls | checks |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | — | — | Sticker rules still failed after the copy retry. | 15.38s | 0.95s | 16.32s | 633 (7%) | 1 | 5, taken away | text has 23 characters (allowed 2–20); text exceeds 12 characters on a line |

## Lunch with Sam

> had lunch with sam today at that little ramen place. we haven't properly caught up in like months. she said yes to the trip!! we're actually going to lisbon in march. still can't believe it.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | catalog calls | requirements calls | checks |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | — | — | Sticker rules still failed after the copy retry. | 15.37s | 0.84s | 16.21s | 631 (7%) | 1 | 5, taken away | text has 27 characters (allowed 2–20); text has 5 words (max 4); text exceeds 12 characters on a line |

## Back at the gym

> first time back at the gym in like six weeks. legs are jelly. i almost turned around in the car park but i went in. did the whole thing. i'm gonna be so sore tomorrow but whatever.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | catalog calls | requirements calls | checks |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | — | — | Sticker rules still failed after the copy retry. | 28.90s | 4.04s | 32.94s | 618 (7%) | 1 | 5, taken away | text has 23 characters (allowed 2–20); text has 5 words (max 4) |

## Said no to the extra project

> so i said no. to the extra project. my manager asked again and i just said i can't take it on right now. my heart was pounding. but she was totally fine about it?? why was i so scared. felt kind of great after.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | catalog calls | requirements calls | checks |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker1 (candy) | too much now | you said no to the extra project and felt a wave of relief after your manager’s reassurance. | 181.50s | 2.60s | 184.10s | 545 (6%) | 1 | 5, taken away | ok |

## A quiet morning

> nothing big. just... woke up before everyone, made coffee, sat by the window and watched it get light. no phone. it was really quiet. i want more mornings like that.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | catalog calls | requirements calls | checks |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker2 (chrome) | coffee / woke up | You woke up early, made coffee, and sat by the window watching the light come on in a quiet moment. | 30.76s | 2.03s | 32.79s | 553 (6%) | 1 | 5, taken away | ok |

## Rainy commute, bad mood

> ugh. missed the bus by like ten seconds, it started pouring, my shoes are soaked. and then the next bus was full. i don't know. long day already and it's nine a.m.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | catalog calls | requirements calls | checks |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | — | — | Sticker rules still failed after the copy retry. | 43.00s | 1.98s | 44.98s | 628 (7%) | 1 | 5, taken away | text has 24 characters (allowed 2–20); text exceeds 12 characters on a line |

## The dog at the park

> there was this dog at the park, like a tiny sausage dog, and it found a stick twice its size and it would not let go. it was dragging it everywhere. i laughed so hard a woman looked at me. made my whole afternoon.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | catalog calls | requirements calls | checks |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | — | — | Sticker rules still failed after the copy retry. | 27.54s | 2.36s | 29.90s | 553 (6%) | 1 | 5, taken away | text has 31 characters (allowed 2–20); text has 5 words (max 4); text exceeds 12 characters on a line |

## Coffee with dad

> took dad to the new cafe on the corner. he tried oat milk for the first time. he did not like it. he made a face i've never seen before. we laughed about it the whole walk home.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | catalog calls | requirements calls | checks |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | — | — | Sticker rules still failed after the copy retry. | 34.43s | 2.09s | 36.52s | 561 (6%) | 1 | 5, taken away | text has 31 characters (allowed 2–20); text has 7 words (max 4); text exceeds 12 characters on a line |

## Pasta at 10pm

> made pasta at like ten pm because why not. just butter and parmesan and way too much pepper. ate it on the couch watching old episodes. honestly perfect.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | catalog calls | requirements calls | checks |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | — | — | Sticker rules still failed after the copy retry. | 37.92s | 2.29s | 40.21s | 544 (6%) | 1 | 5, taken away | text has 29 characters (allowed 2–20); text exceeds 12 characters on a line |

## Grandma's recipe (bittersweet)

> i made nani's dal today. first time since she passed. i had her handwriting on the card, the little notes in the margins. it didn't taste exactly like hers but it was close. i cried a bit. it was nice though, like she was in the kitchen.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | catalog calls | requirements calls | checks |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | — | — | May contain sensitive content | 62.47s | — | 62.47s | — | 1 | 5, taken away | failed |

## Exam tomorrow

> exam tomorrow. i've done what i can i think. my brain feels full. trying to just go to bed early and not open the notes again. okay. okay. it's fine.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | catalog calls | requirements calls | checks |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | — | — | May contain unsafe content | 1.33s | — | 1.33s | — | 0 | 0 | failed |

## Sunset walk

> went for a walk after dinner and the sky went completely pink. like unreal pink. everyone on the street stopped to look up. i took like forty photos and none of them got it.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | catalog calls | requirements calls | checks |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker1 (candy) | pink sky moment | You walked after dinner as the sky turned unreal pink, drawing everyone’s attention. | 31.15s | 1.98s | 33.12s | 524 (6%) | 1 | 5, taken away | ok |

## Sixteen days in the new flat

> sixteen days in the new flat. today it finally smells like us? like our candles and our laundry. i unpacked the last box and put the plant on the shelf. it feels like home now.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | catalog calls | requirements calls | checks |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker2 (chrome) | sixteen / plant | You unpacked the last box and put the plant on the shelf, and it finally smelled like home. | 31.84s | 1.20s | 33.04s | 588 (7%) | 1 | 5, taken away | ok |

## Rambling, lots going on

> okay so a lot happened um. work was fine, kind of boring. then i bumped into priya at the station which was random, we got a drink. oh and the plant has a new leaf. and i finally booked the dentist. anyway yeah. good day i think? yeah, a good day.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | catalog calls | requirements calls | checks |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker3 (label) | good day | You bumped into Priya at the station, got a drink, saw the plant’s new leaf, booked the dentist, and felt it was a good day. | 31.64s | 1.17s | 32.81s | 691 (8%) | 1 | 5, taken away | ok |

## Fresh-session copy retries

| scenario | run | first text | first checks | retry text | outcome |
|---|---|---|---|---|---|
| car-cry | 1 | i cried. the song came on | text has 25 characters (allowed 2–20); text has 6 words (max 4); text exceeds 12 characters on a line | song played \| felt light | text has 23 characters (allowed 2–20) |
| got-the-job | 1 | I GOT IT. i got the job. they just called, i'm literally shaking. i've been waiting three weeks and i thought i bombed the second interview. i start in january. i have to call my mum. | text has 183 characters (allowed 2–20); text has 36 words (max 4); text exceeds 12 characters on a line | JOB SECURED! \| START JAN | text has 23 characters (allowed 2–20); text exceeds 12 characters on a line |
| lunch-sam | 1 | lunch with sam today at that little ramen place. we haven't properly caught up in like months. she said yes to the trip!! we're actually going to lisbon in march. still can't believe it. | text has 186 characters (allowed 2–20); text has 34 words (max 4); text exceeds 12 characters on a line | lunch with sam \| lisbon trip | text has 27 characters (allowed 2–20); text has 5 words (max 4); text exceeds 12 characters on a line |
| gym-back | 1 | first time back at the gym. legs are jelly. i almost turned around in the car park but i went in. did the whole thing. i'm gonna be so sore tomorrow but whatever. | text has 162 characters (allowed 2–20); text has 33 words (max 4); text exceeds 12 characters on a line | Back at gym \| legs jelly | text has 23 characters (allowed 2–20); text has 5 words (max 4) |
| said-no | 1 | i can't handle it now | text has 21 characters (allowed 2–20); text has 5 words (max 3) | too much now | recovered |
| quiet-morning | 1 | nothing big | text has 11 characters (allowed 2–7); text has 2 words (max 1); secondText has 0 characters (allowed 2–10); secondText must have text on every line | coffee / woke up | recovered |
| rainy-commute | 1 | ugh. missed the bus by like ten seconds, it started pouring, my shoes are soaked. and then the next bus was full. i don't know. long day already and it's nine a.m. | text has 163 characters (allowed 2–20); text has 32 words (max 4); text exceeds 12 characters on a line | missed bus \| soaked shoes | text has 24 characters (allowed 2–20); text exceeds 12 characters on a line |
| dog-park | 1 | Tiny dog held stick | text exceeds 12 characters on a line | Tiny sausage dog \| Dragged stick | text has 31 characters (allowed 2–20); text has 5 words (max 4); text exceeds 12 characters on a line |
| dad-cafe | 1 | dad tried oat milk \| made a face | text has 31 characters (allowed 2–20); text has 7 words (max 4); text exceeds 12 characters on a line | dad tried oat milk \| made a face | text has 31 characters (allowed 2–20); text has 7 words (max 4); text exceeds 12 characters on a line |
| late-pasta | 1 | pasta \| butter parmesan pepper | text has 29 characters (allowed 2–20); text exceeds 12 characters on a line | pasta \| butter parmesan pepper | text has 29 characters (allowed 2–20); text exceeds 12 characters on a line |
| sunset-walk | 1 | after dinner the sky became unreal pink | text has 39 characters (allowed 2–20); text has 7 words (max 3) | pink sky moment | recovered |
| sixteen-days | 1 | sixteen | secondText has 0 characters (allowed 2–10); secondText must have text on every line | sixteen / plant | recovered |
| ramble | 1 | okay so a lot happened. work was fine, kind of boring. then i bumped into priya at the station which was random, we got a drink. oh and the plant has a new leaf. and i finally booked the dentist. anyway yeah. good day i think? yeah, a good day. | text has 244 characters (allowed 2–20); text has 50 words (max 4); text exceeds 12 characters on a line | good day | recovered |
