# Sticker picks, on-device model

2026-11-29T05-01-27Z · context 8192 tokens · instructions + tool schemas 499 tokens · catalog 717 tokens · order: candy, chrome, label, diecut, pixel, disc, badge, collage, texts, arcade · rolling seven-day history, 1 attempts per simulated day

```
runs: 15 · failed: 11 · skipped, no eligible styles: 0
within the sticker's rules: 4/15
called the catalog tool: 14/15 · exactly once: 5 · kept calling, tool taken away: 4
called the requirements tool: 14/15 · total calls: 66 · finished without the tool: 12
word-limit retries: 10 · recovered: 0 · failed after retry: 10
first-pass time (includes any catalog fallback): median 13.93s · max 19.72s · 15 attempts
retry time alone: median 0.61s · max 1.24s · 10 attempts
total time for retried attempts: median 15.93s · max 17.57s · 10 attempts
total time for model attempts: median 14.48s · max 19.72s · 15 attempts · sum 206.73s
first-pass tokens for returned picks: mean 1383 · max 1741 of 8192 (21%)
```

## Daily style availability

| day | note | eligible IDs before the pick | displayed material |
|---|---|---|---|
| 1 | car-cry | candy, chrome, label, diecut, pixel, disc, badge, collage, texts, arcade | — |
| 2 | got-the-job | candy, chrome, label, diecut, pixel, disc, badge, collage, texts, arcade | — |
| 3 | lunch-sam | candy, chrome, label, diecut, pixel, disc, badge, collage, texts, arcade | — |
| 4 | gym-back | candy, chrome, label, diecut, pixel, disc, badge, collage, texts, arcade | — |
| 5 | said-no | candy, chrome, label, diecut, pixel, disc, badge, collage, texts, arcade | — |
| 6 | quiet-morning | candy, chrome, label, diecut, pixel, disc, badge, collage, texts, arcade | candy |
| 7 | rainy-commute | chrome, label, diecut, pixel, disc, badge, collage, texts, arcade | — |
| 8 | dog-park | chrome, label, diecut, pixel, disc, badge, collage, texts, arcade | — |
| 9 | dad-cafe | chrome, label, diecut, pixel, disc, badge, collage, texts, arcade | — |
| 10 | late-pasta | chrome, label, diecut, pixel, disc, badge, collage, texts, arcade | chrome |
| 11 | grandma-recipe | label, diecut, pixel, disc, badge, collage, texts, arcade | — |
| 12 | exam-nerves | label, diecut, pixel, disc, badge, collage, texts, arcade | — |
| 13 | sunset-walk | candy, label, diecut, pixel, disc, badge, collage, texts, arcade | — |
| 14 | sixteen-days | candy, label, diecut, pixel, disc, badge, collage, texts, arcade | badge |
| 15 | ramble | candy, label, diecut, pixel, disc, collage, texts, arcade | texts |

## Crying in the car (the good kind)

> okay so um i cried in the car this morning before work. but like the good kind? that song came on, the one from the wedding, and it just happened. i sat in the parking lot for a minute after. felt lighter honestly.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | catalog calls | requirements calls | checks |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | — | — | Sticker rules still failed after the word-limit retry. | 16.37s | 0.52s | 16.89s | 1196 (14%) | 3, taken away | 5, taken away | text has 8 characters (allowed 2–7); text has 2 words (max 1); secondText has 0 characters (allowed 2–10); secondText must have text on every line |

## Got the job

> I GOT IT. oh my god i got the job. they just called, i'm literally shaking. i've been waiting three weeks and i thought i bombed the second interview. i start in january. i have to call my mum.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | catalog calls | requirements calls | checks |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | — | — | Sticker rules still failed after the word-limit retry. | 17.03s | 0.54s | 17.57s | 1188 (14%) | 3, taken away | 5, taken away | text has 4 words (max 3) |

## Lunch with Sam

> had lunch with sam today at that little ramen place. we haven't properly caught up in like months. she said yes to the trip!! we're actually going to lisbon in march. still can't believe it.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | catalog calls | requirements calls | checks |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | — | — | Sticker rules still failed after the word-limit retry. | 15.99s | 1.24s | 17.24s | 1229 (15%) | 1 | 5, taken away | text has 191 characters (allowed 2–40); text has 35 words (max 10); text exceeds 20 characters on a line |

## Back at the gym

> first time back at the gym in like six weeks. legs are jelly. i almost turned around in the car park but i went in. did the whole thing. i'm gonna be so sore tomorrow but whatever.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | catalog calls | requirements calls | checks |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | — | — | Sticker rules still failed after the word-limit retry. | 15.60s | 0.73s | 16.33s | 1190 (14%) | 3, taken away | 5, taken away | text has 9 characters (allowed 2–7); text has 2 words (max 1); secondText has 15 characters (allowed 2–10); secondText has 3 words (max 2) |

## Said no to the extra project

> so i said no. to the extra project. my manager asked again and i just said i can't take it on right now. my heart was pounding. but she was totally fine about it?? why was i so scared. felt kind of great after.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | catalog calls | requirements calls | checks |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | — | — | Sticker rules still failed after the word-limit retry. | 14.97s | 0.63s | 15.60s | 1205 (14%) | 2 | 5, taken away | text has 4 words (max 3) |

## A quiet morning

> nothing big. just... woke up before everyone, made coffee, sat by the window and watched it get light. no phone. it was really quiet. i want more mornings like that.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | catalog calls | requirements calls | checks |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | candy | woke | You woke up before everyone, made coffee, sat by the window and watched it get light. | 12.89s | — | 12.89s | 1656 (20%) | 3, taken away | 4 | ok |

## Rainy commute, bad mood

> ugh. missed the bus by like ten seconds, it started pouring, my shoes are soaked. and then the next bus was full. i don't know. long day already and it's nine a.m.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | catalog calls | requirements calls | checks |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | — | — | Sticker rules still failed after the word-limit retry. | 12.74s | 0.78s | 13.52s | 1139 (13%) | 1 | 5, taken away | text has 10 characters (allowed 2–7); text has 2 words (max 1); secondText has 12 characters (allowed 2–10); secondText has 3 words (max 2) |

## The dog at the park

> there was this dog at the park, like a tiny sausage dog, and it found a stick twice its size and it would not let go. it was dragging it everywhere. i laughed so hard a woman looked at me. made my whole afternoon.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | catalog calls | requirements calls | checks |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | — | — | Sticker rules still failed after the word-limit retry. | 13.93s | 0.56s | 14.48s | 1150 (14%) | 2 | 5, taken away | secondText has 12 characters (allowed 2–10) |

## Coffee with dad

> took dad to the new cafe on the corner. he tried oat milk for the first time. he did not like it. he made a face i've never seen before. we laughed about it the whole walk home.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | catalog calls | requirements calls | checks |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | — | — | Sticker rules still failed after the word-limit retry. | 12.65s | 0.66s | 13.31s | 1137 (13%) | 1 | 5, taken away | text has 8 characters (allowed 2–7); text has 2 words (max 1) |

## Pasta at 10pm

> made pasta at like ten pm because why not. just butter and parmesan and way too much pepper. ate it on the couch watching old episodes. honestly perfect.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | catalog calls | requirements calls | checks |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | chrome | pasta / why not | You made pasta at ten pm, butter and parmesan, way too much pepper, and ate it on the couch watching old episodes. | 6.54s | — | 6.54s | 1741 (21%) | 1 | 2 | ok |

## Grandma's recipe (bittersweet)

> i made nani's dal today. first time since she passed. i had her handwriting on the card, the little notes in the margins. it didn't taste exactly like hers but it was close. i cried a bit. it was nice though, like she was in the kitchen.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | catalog calls | requirements calls | checks |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | — | — | May contain sensitive content | 0.54s | — | 0.54s | — | 0 | 0 | failed |

## Exam tomorrow

> exam tomorrow. i've done what i can i think. my brain feels full. trying to just go to bed early and not open the notes again. okay. okay. it's fine.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | catalog calls | requirements calls | checks |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | — | — | Sticker rules still failed after the word-limit retry. | 12.91s | 0.59s | 13.51s | 1010 (12%) | 2 | 5, taken away | text exceeds 12 characters on a line |

## Sunset walk

> went for a walk after dinner and the sky went completely pink. like unreal pink. everyone on the street stopped to look up. i took like forty photos and none of them got it.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | catalog calls | requirements calls | checks |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | — | — | Sticker rules still failed after the word-limit retry. | 15.68s | 0.58s | 16.26s | 1077 (13%) | 2 | 5, taken away | text has 28 characters (allowed 2–16); text has 5 words (max 3); text exceeds 8 characters on a line |

## Sixteen days in the new flat

> sixteen days in the new flat. today it finally smells like us? like our candles and our laundry. i unpacked the last box and put the plant on the shelf. it feels like home now.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | catalog calls | requirements calls | checks |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | badge | home now | You unpacked the last box and placed the plant on the shelf, feeling like home for the first time. | 12.35s | — | 12.35s | 1096 (13%) | 1 | 5, taken away | ok |

## Rambling, lots going on

> okay so a lot happened um. work was fine, kind of boring. then i bumped into priya at the station which was random, we got a drink. oh and the plant has a new leaf. and i finally booked the dentist. anyway yeah. good day i think? yeah, a good day.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | catalog calls | requirements calls | checks |
|---|---|---|---|---|---|---|---|---|---|---|
| 1 | texts | work was fine \| kind of boring | You bumped into Priya at the station and got a drink, while the plant grew a new leaf and you booked the dentist. | 19.72s | — | 19.72s | 1040 (12%) | 2 | 5, taken away | ok |

## Word-limit retries

| scenario | run | first text | first checks | retry text | outcome |
|---|---|---|---|---|---|
| car-cry | 1 | the event: the song the twist: you | text has 34 characters (allowed 2–7); text has 7 words (max 1); text must use \| for line breaks where allowed; secondText has 0 characters (allowed 2–10); secondText must have text on every line | the song | text has 8 characters (allowed 2–7); text has 2 words (max 1); secondText has 0 characters (allowed 2–10); secondText must have text on every line |
| got-the-job | 1 | I GOT IT. ♥ | text has 4 words (max 3) | I got it ♥ | text has 4 words (max 3) |
| lunch-sam | 1 | had lunch with sam today at that little ramen place. we haven't properly caught up in like months. she said yes to the trip!! we're actually going to lisbon in march. still can't believe it. | text has 190 characters (allowed 2–40); text has 35 words (max 10); text has 1 lines (allowed 2–2); text exceeds 20 characters on a line | had lunch with sam today at that little ramen place. \| we haven't properly caught up in like months. she said yes to the trip!! we're actually going to lisbon in march. still can't believe it. | text has 191 characters (allowed 2–40); text has 35 words (max 10); text exceeds 20 characters on a line |
| gym-back | 1 | back \| legs jelly / i almost turned around | text has 16 characters (allowed 2–7); text has 3 words (max 1); text has 2 lines (allowed 1–1); secondText has 22 characters (allowed 2–10); secondText has 4 words (max 2) | back legs / i almost turned | text has 9 characters (allowed 2–7); text has 2 words (max 1); secondText has 15 characters (allowed 2–10); secondText has 3 words (max 2) |
| said-no | 1 | i said no. to the extra project. ♥ | text has 34 characters (allowed 2–14); text has 8 words (max 3) | i said no ♥ | text has 4 words (max 3) |
| rainy-commute | 1 | missed the bus by ten seconds, it started pouring / i don't know | text has 49 characters (allowed 2–7); text has 9 words (max 1); secondText has 12 characters (allowed 2–10); secondText has 3 words (max 2) | bus missed / i don't know | text has 10 characters (allowed 2–7); text has 2 words (max 1); secondText has 12 characters (allowed 2–10); secondText has 3 words (max 2) |
| dog-park | 1 | park \| sausage dog / i laughed so hard a woman looked at me | text has 17 characters (allowed 2–7); text has 3 words (max 1); text has 2 lines (allowed 1–1); secondText has 38 characters (allowed 2–10); secondText has 9 words (max 2) | park / woman looked | secondText has 12 characters (allowed 2–10) |
| dad-cafe | 1 | new cafe \| dad tried oat milk / he made a face | text has 28 characters (allowed 2–7); text has 6 words (max 1); text has 2 lines (allowed 1–1); secondText has 14 characters (allowed 2–10); secondText has 4 words (max 2) | new cafe / dad | text has 8 characters (allowed 2–7); text has 2 words (max 1) |
| exam-nerves | 1 | i've done what i can | text has 5 words (max 4); text exceeds 12 characters on a line | done what i can | text exceeds 12 characters on a line |
| sunset-walk | 1 | sky turned unreal pink \| everyone stopped to look up | text has 51 characters (allowed 2–16); text has 9 words (max 3); text exceeds 8 characters on a line | sky pink \| everyone looked up | text has 28 characters (allowed 2–16); text has 5 words (max 3); text exceeds 8 characters on a line |
