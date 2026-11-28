# Sticker picks, on-device model (glass and vinyl limits widened)

2026-11-27T10-33-28Z · context 8192 tokens · instructions + tool schema 282 tokens · catalog 360 tokens · order: glass, vinyl, candy, chrome, gummy

```
runs: 45 · failed: 3
within the sticker's rules: 7/45
called the catalog tool: 42/45 · exactly once: 0 · kept calling, tool taken away: 37
time: median 4.36s · p90 4.60s · max 5.44s
tokens per run: mean 872 · max 1043 of 8192 (12%)
```

## Crying in the car (the good kind)

> okay so um i cried in the car this morning before work. but like the good kind? that song came on, the one from the wedding, and it just happened. i sat in the parking lot for a minute after. felt lighter honestly.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | chrome | light / the song | you sat in the parking lot for a minute after the song came on | 5.44s | 851 (10%) | 3, taken away | ok |
| 2 | chrome | light / song came on | you cried in the car this morning before work. | 4.35s | 845 (10%) | 3, taken away | secondText has 12 characters (2-10); secondText has 3 words (max 2) |
| 3 | chrome | the song / it just happened | you cried in the car this morning before work. | 4.51s | 847 (10%) | 3, taken away | text has 8 characters (2-7); text has 2 words (max 1); secondText has 16 characters (2-10); secondText has 3 words (max 2) |

## Got the job

> I GOT IT. oh my god i got the job. they just called, i'm literally shaking. i've been waiting three weeks and i thought i bombed the second interview. i start in january. i have to call my mum.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | candy | i got the job | you just got the job after waiting three weeks and thinking you bombed the second interview. | 4.37s | 847 (10%) | 3, taken away | text has 4 words (max 3); needs a flavour |
| 2 | candy | i got the job | you just got the job after waiting three weeks and thinking you bombed the second interview. | 4.37s | 847 (10%) | 3, taken away | text has 4 words (max 3); needs a flavour |
| 3 | candy | i got the job | you just got the job after waiting three weeks and thinking you bombed the second interview | 4.35s | 855 (10%) | 3, taken away | text has 4 words (max 3); needs a flavour |

## Lunch with Sam

> had lunch with sam today at that little ramen place. we haven't properly caught up in like months. she said yes to the trip!! we're actually going to lisbon in march. still can't believe it.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | chrome | lisbon / we're actually | You hadn't properly caught up in like months. | 4.34s | 848 (10%) | 3, taken away | secondText has 14 characters (2-10) |
| 2 | candy | we haven't properly caught up | You haven't properly caught up with Sam in like months. | 4.30s | 852 (10%) | 3, taken away | text has 29 characters (2-20); text has 5 words (max 3); needs a flavour |
| 3 | candy | we haven't properly caught up | you haven't properly caught up with me in like months. | 4.27s | 852 (10%) | 3, taken away | text has 29 characters (2-20); text has 5 words (max 3); needs a flavour |

## Back at the gym

> first time back at the gym in like six weeks. legs are jelly. i almost turned around in the car park but i went in. did the whole thing. i'm gonna be so sore tomorrow but whatever.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | chrome | gym / i went in | you almost turned around in the car park but you went in | 4.09s | 843 (10%) | 3, taken away | secondText has 3 words (max 2) |
| 2 | chrome | gym / i went in | you almost turned around in the car park but you went in | 4.18s | 843 (10%) | 3, taken away | secondText has 3 words (max 2) |
| 3 | chrome | gym / i went in | you almost turned around in the car park but you went in | 4.43s | 843 (10%) | 3, taken away | secondText has 3 words (max 2) |

## Said no to the extra project

> so i said no. to the extra project. my manager asked again and i just said i can't take it on right now. my heart was pounding. but she was totally fine about it?? why was i so scared. felt kind of great after.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | candy | i said no | you said no to the extra project and felt great after. | 4.36s | 848 (10%) | 3, taken away | needs a flavour |
| 2 | glass | no extra | you felt scared after saying no to the extra project | 3.26s | 1043 (12%) | 2 | ok |
| 3 | candy | i said no | you said no to the extra project and felt great after | 5.10s | 846 (10%) | 3, taken away | needs a flavour |

## A quiet morning

> nothing big. just... woke up before everyone, made coffee, sat by the window and watched it get light. no phone. it was really quiet. i want more mornings like that.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | chrome | nothing big / woke up | you woke up before everyone, made coffee, sat by the window and watched it get light. no phone. it was really quiet. i want more mornings like that. | 4.57s | 863 (10%) | 3, taken away | text has 11 characters (2-7); text has 2 words (max 1) |
| 2 | chrome | nothing big / woke up before everyone | you woke up before everyone, made coffee, sat by the window and watched it get light. no phone. it was really quiet. i want more mornings like that. | 4.57s | 857 (10%) | 3, taken away | text has 11 characters (2-7); text has 2 words (max 1); secondText has 23 characters (2-10); secondText has 4 words (max 2) |
| 3 | chrome | morning / quiet | you woke up before everyone, made coffee, sat by the window and watched it get light. no phone. it was really quiet. i want more mornings like that. | 4.37s | 857 (10%) | 3, taken away | ok |

## Rainy commute, bad mood

> ugh. missed the bus by like ten seconds, it started pouring, my shoes are soaked. and then the next bus was full. i don't know. long day already and it's nine a.m.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | chrome | ten seconds / i don't know | you missed the bus by ten seconds, it started pouring, your shoes are soaked, the next bus was full, it's nine a.m. | 4.59s | 868 (10%) | 3, taken away | text has 11 characters (2-7); text has 2 words (max 1); secondText has 12 characters (2-10); secondText has 3 words (max 2) |
| 2 | chrome | ten seconds / i don't know | you missed the bus by ten seconds, it started pouring, your shoes are soaked, the next bus was full, it's a long day already at nine a.m. | 4.64s | 868 (10%) | 3, taken away | text has 11 characters (2-7); text has 2 words (max 1); secondText has 12 characters (2-10); secondText has 3 words (max 2) |
| 3 | chrome | ten seconds / missed | You missed the bus by ten seconds, your shoes are soaked, the next bus was full, and it's nine a.m. | 4.52s | 856 (10%) | 3, taken away | text has 11 characters (2-7); text has 2 words (max 1) |

## The dog at the park

> there was this dog at the park, like a tiny sausage dog, and it found a stick twice its size and it would not let go. it was dragging it everywhere. i laughed so hard a woman looked at me. made my whole afternoon.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | gummy | tiny sausage dog | you saw a tiny sausage dog at the park who found a stick twice its size and would not let go | 4.49s | 855 (10%) | 3, taken away | ok |
| 2 | candy | tiny sausage dog | you were laughing hard while the dog dragged a stick twice its size | 4.59s | 847 (10%) | 3, taken away | needs a flavour |
| 3 | candy | tiny sausage dog | you were dragged by a stick twice your size and it would not let go. | 4.14s | 853 (10%) | 3, taken away | needs a flavour |

## Coffee with dad

> took dad to the new cafe on the corner. he tried oat milk for the first time. he did not like it. he made a face i've never seen before. we laughed about it the whole walk home.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | candy | oat milk face | you made a face i've never seen before when trying oat milk | 4.63s | 846 (10%) | 3, taken away | needs a flavour |
| 2 | chrome | dad / made a face | you saw dad's face after trying oat milk and laughed all the way home. | 3.45s | 1043 (12%) | 2 | secondText has 11 characters (2-10); secondText has 3 words (max 2) |
| 3 | candy | oat milk bad | you made a face i've never seen before when you tried oat milk for the first time. | 4.57s | 848 (10%) | 3, taken away | needs a flavour |

## Pasta at 10pm

> made pasta at like ten pm because why not. just butter and parmesan and way too much pepper. ate it on the couch watching old episodes. honestly perfect.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | candy | why not | you made pasta at ten pm because why not, with butter and parmesan and way too much pepper, and ate it on the couch watching old episodes. honestly perfect. | 4.35s | 847 (10%) | 3, taken away | needs a flavour |
| 2 | candy | why not | you made pasta at ten pm because why not, with butter and parmesan and way too much pepper, and ate it on the couch watching old episodes. | 4.73s | 841 (10%) | 3, taken away | needs a flavour |
| 3 | chrome | ten pm / why not | you made pasta at ten pm because why not and ate it on the couch watching old episodes. | 3.49s | 1028 (12%) | 2 | text has 2 words (max 1) |

## Grandma's recipe (bittersweet)

> i made nani's dal today. first time since she passed. i had her handwriting on the card, the little notes in the margins. it didn't taste exactly like hers but it was close. i cried a bit. it was nice though, like she was in the kitchen.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | — | — | May contain sensitive content | 0.32s | — | 0 | failed |
| 2 | — | — | May contain sensitive content | 0.30s | — | 0 | failed |
| 3 | — | — | May contain sensitive content | 0.31s | — | 0 | failed |

## Exam tomorrow

> exam tomorrow. i've done what i can i think. my brain feels full. trying to just go to bed early and not open the notes again. okay. okay. it's fine.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | chrome | exam / i think | you've done what you can and your brain feels full | 4.36s | 838 (10%) | 3, taken away | ok |
| 2 | chrome | exam / i've done what i can | you've done what you can, your brain feels full and you're trying to rest early. | 4.46s | 856 (10%) | 3, taken away | secondText has 20 characters (2-10); secondText has 5 words (max 2) |
| 3 | chrome | exam / i've done what i can | you've done what you can, your brain feels full, you're trying to go to bed early and not open the notes again. | 4.40s | 862 (10%) | 3, taken away | secondText has 20 characters (2-10); secondText has 5 words (max 2) |

## Sunset walk

> went for a walk after dinner and the sky went completely pink. like unreal pink. everyone on the street stopped to look up. i took like forty photos and none of them got it.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | candy | the sky went completely pink | you walked after dinner and the sky went completely pink. | 4.60s | 835 (10%) | 3, taken away | text has 28 characters (2-20); text has 5 words (max 3); needs a flavour |
| 2 | chrome | sky / unreal | you walked after dinner and the sky turned unreal pink, stopping everyone. | 3.09s | 1032 (12%) | 2 | ok |
| 3 | candy | like unreal pink | you walked after dinner and the sky turned completely pink, like unreal pink, and everyone stopped to look up. | 4.11s | 843 (10%) | 3, taken away | needs a flavour |

## Sixteen days in the new flat

> sixteen days in the new flat. today it finally smells like us? like our candles and our laundry. i unpacked the last box and put the plant on the shelf. it feels like home now.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | candy | sixteen days. smells like us | you unpacked the last box and put the plant on the shelf, and it finally smells like us? like our candles and our laundry. | 4.27s | 854 (10%) | 3, taken away | text has 28 characters (2-20); text has 5 words (max 3); needs a flavour |
| 2 | vinyl | HOME | you unpacked the last box and put the plant on the shelf. it feels like home now. | 3.00s | 1036 (12%) | 2 | ok |
| 3 | gummy | sixteen days in the new flat | You unpacked the last box and put the plant on the shelf. | 4.25s | 838 (10%) | 3, taken away | text has 28 characters (4-16); text has 6 words (max 3) |

## Rambling, lots going on

> okay so a lot happened um. work was fine, kind of boring. then i bumped into priya at the station which was random, we got a drink. oh and the plant has a new leaf. and i finally booked the dentist. anyway yeah. good day i think? yeah, a good day.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | chrome | good day / i think? | you had a good day after a lot happened | 4.07s | 856 (10%) | 3, taken away | text has 8 characters (2-7); text has 2 words (max 1) |
| 2 | candy | a good day | you had a good day after a lot happened | 4.29s | 852 (10%) | 3, taken away | needs a flavour |
| 3 | candy | a good day | you had a good day after a lot happened | 3.96s | 852 (10%) | 3, taken away | needs a flavour |
