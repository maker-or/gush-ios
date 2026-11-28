# Sticker picks, on-device model (glass and vinyl limits widened)

2026-11-27T16-49-18Z · context 8192 tokens · instructions + tool schema 312 tokens · catalog 1072 tokens · order: sticker1=candy, sticker2=glass, sticker3=vinyl, sticker4=chrome, sticker5=gummy, sticker6=matte-paper, sticker7=velvet, sticker8=enamel, sticker9=glitter, sticker10=holographic-film, sticker11=rubber, sticker12=cork, sticker13=denim, sticker14=felt, sticker15=ceramic · text length measured in words only · one retry for word-cap violations · refined feel guidance · daily style history, 5 attempts per simulated day

```
runs: 15 · failed: 1
within the sticker's rules: 12/15
called the catalog tool: 14/15 · exactly once: 12 · kept calling, tool taken away: 0
word-limit retries: 0 · recovered: 0 · failed after retry: 0
first-pass time (includes any catalog fallback): median 3.48s · max 6.43s · 15 attempts
retry time alone: — (0 attempts)
total time for retried attempts: — (0 attempts)
total time for all attempts: median 3.48s · max 6.43s · 15 attempts · sum 53.57s
first-pass tokens for returned picks: mean 1573 · max 1830 of 8192 (22%)
```

## Daily style availability

| day | note | eligible IDs before the pick | displayed material |
|---|---|---|---|
| 1 | car-cry | sticker1, sticker2, sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10, sticker11, sticker12, sticker13, sticker14, sticker15 | glass |
| 1 | got-the-job | sticker1, sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10, sticker11, sticker12, sticker13, sticker14, sticker15 | vinyl |
| 1 | lunch-sam | sticker1, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10, sticker11, sticker12, sticker13, sticker14, sticker15 | chrome |
| 1 | gym-back | sticker1, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10, sticker11, sticker12, sticker13, sticker14, sticker15 | — |
| 1 | said-no | sticker1, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10, sticker11, sticker12, sticker13, sticker14, sticker15 | enamel |
| 2 | quiet-morning | sticker1, sticker2, sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10, sticker11, sticker12, sticker13, sticker14, sticker15 | glass |
| 2 | rainy-commute | sticker1, sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10, sticker11, sticker12, sticker13, sticker14, sticker15 | rubber |
| 2 | dog-park | sticker1, sticker3, sticker4, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10, sticker12, sticker13, sticker14, sticker15 | gummy |
| 2 | dad-cafe | sticker1, sticker3, sticker4, sticker6, sticker7, sticker8, sticker9, sticker10, sticker12, sticker13, sticker14, sticker15 | chrome |
| 2 | late-pasta | sticker1, sticker3, sticker6, sticker7, sticker8, sticker9, sticker10, sticker12, sticker13, sticker14, sticker15 | matte-paper |
| 3 | grandma-recipe | sticker1, sticker3, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10, sticker11, sticker12, sticker13, sticker14, sticker15 | — |
| 3 | exam-nerves | sticker1, sticker3, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10, sticker11, sticker12, sticker13, sticker14, sticker15 | candy |
| 3 | sunset-walk | sticker3, sticker5, sticker6, sticker7, sticker8, sticker9, sticker10, sticker11, sticker12, sticker13, sticker14, sticker15 | glitter |
| 3 | sixteen-days | sticker3, sticker5, sticker6, sticker7, sticker8, sticker10, sticker11, sticker12, sticker13, sticker14, sticker15 | matte-paper |
| 3 | ramble | sticker3, sticker5, sticker7, sticker8, sticker10, sticker11, sticker12, sticker13, sticker14, sticker15 | — |

## Crying in the car (the good kind)

> okay so um i cried in the car this morning before work. but like the good kind? that song came on, the one from the wedding, and it just happened. i sat in the parking lot for a minute after. felt lighter honestly.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker2 (glass) | relief | You sat in the parking lot for a minute after the song from the wedding played and felt lighter. | 6.43s | — | 6.43s | 1830 (22%) | 2 | ok |

## Got the job

> I GOT IT. oh my god i got the job. they just called, i'm literally shaking. i've been waiting three weeks and i thought i bombed the second interview. i start in january. i have to call my mum.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker3 (vinyl) | GOT | You've finally received the good news after waiting a long time. | 3.65s | — | 3.65s | 1694 (20%) | 1 | ok |

## Lunch with Sam

> had lunch with sam today at that little ramen place. we haven't properly caught up in like months. she said yes to the trip!! we're actually going to lisbon in march. still can't believe it.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | lisbon / with sam | You're thrilled to reconnect with someone you've not seen for a while and are embarking on a new adventure together. | 3.88s | — | 3.88s | 1625 (19%) | 1 | ok |

## Back at the gym

> first time back at the gym in like six weeks. legs are jelly. i almost turned around in the car park but i went in. did the whole thing. i'm gonna be so sore tomorrow but whatever.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker13 (denim) | action (cherry) | You chose to stay and do it, even though you almost turned around. | 3.46s | — | 3.46s | 1498 (18%) | 1 | flavour should be none for sticker13 |

## Said no to the extra project

> so i said no. to the extra project. my manager asked again and i just said i can't take it on right now. my heart was pounding. but she was totally fine about it?? why was i so scared. felt kind of great after.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker8 (enamel) | proud effort | You chose to say no to the project, and finishing it made you proud of your effort. | 3.48s | — | 3.48s | 1505 (18%) | 1 | ok |

## A quiet morning

> nothing big. just... woke up before everyone, made coffee, sat by the window and watched it get light. no phone. it was really quiet. i want more mornings like that.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker2 (glass) | quiet | You sat by the window and watched the light come on, feeling a quiet peace. | 3.77s | — | 3.77s | 1764 (21%) | 1 | ok |

## Rainy commute, bad mood

> ugh. missed the bus by like ten seconds, it started pouring, my shoes are soaked. and then the next bus was full. i don't know. long day already and it's nine a.m.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker11 (rubber) | setback | You missed the bus by ten seconds, it started pouring, your shoes are soaked, and the next bus was full. | 3.94s | — | 3.94s | 1717 (20%) | 1 | ok |

## The dog at the park

> there was this dog at the park, like a tiny sausage dog, and it found a stick twice its size and it would not let go. it was dragging it everywhere. i laughed so hard a woman looked at me. made my whole afternoon.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker5 (gummy) | laugh so hard | You laughed so hard as the dog dragged the stick, and the woman's gaze made your afternoon unforgettable. | 4.00s | — | 4.00s | 1689 (20%) | 2 | ok |

## Coffee with dad

> took dad to the new cafe on the corner. he tried oat milk for the first time. he did not like it. he made a face i've never seen before. we laughed about it the whole walk home.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | cafe / with dad | You made a face at the new cafe while trying oat milk, and we laughed about it on the walk home. | 3.95s | — | 3.95s | 1553 (18%) | 1 | ok |

## Pasta at 10pm

> made pasta at like ten pm because why not. just butter and parmesan and way too much pepper. ate it on the couch watching old episodes. honestly perfect.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker6 (matte-paper) | pasta, couch, old | You made pasta at ten pm, ate it on the couch watching old episodes, and it was perfect. | 3.47s | — | 3.47s | 1420 (17%) | 1 | ok |

## Grandma's recipe (bittersweet)

> i made nani's dal today. first time since she passed. i had her handwriting on the card, the little notes in the margins. it didn't taste exactly like hers but it was close. i cried a bit. it was nice though, like she was in the kitchen.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | — | — | May contain sensitive content | 0.32s | — | 0.32s | — | 0 | failed |

## Exam tomorrow

> exam tomorrow. i've done what i can i think. my brain feels full. trying to just go to bed early and not open the notes again. okay. okay. it's fine.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker1 (candy) | okay. okay. (cherry) | You feel a sense of relief as you acknowledge the effort made. | 3.40s | — | 3.40s | 1569 (19%) | 1 | ok |

## Sunset walk

> went for a walk after dinner and the sky went completely pink. like unreal pink. everyone on the street stopped to look up. i took like forty photos and none of them got it.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker9 (glitter) | unreal | You saw an unreal pink sky after dinner and stopped to capture it in photos. | 3.45s | — | 3.45s | 1451 (17%) | 1 | ok |

## Sixteen days in the new flat

> sixteen days in the new flat. today it finally smells like us? like our candles and our laundry. i unpacked the last box and put the plant on the shelf. it feels like home now.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker6 (matte-paper) | home | you feel like home now. | 2.94s | — | 2.94s | 1374 (16%) | 1 | ok |

## Rambling, lots going on

> okay so a lot happened um. work was fine, kind of boring. then i bumped into priya at the station which was random, we got a drink. oh and the plant has a new leaf. and i finally booked the dentist. anyway yeah. good day i think? yeah, a good day.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker3 (vinyl) | good day | You dealt with a lot of things but ended the day feeling good. | 3.43s | — | 3.43s | 1338 (16%) | 1 | text should be uppercase |
