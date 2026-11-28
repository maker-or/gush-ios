# Sticker picks, on-device model (glass and vinyl limits widened)

2026-11-27T10-47-16Z · context 8192 tokens · instructions + tool schema 282 tokens · catalog 373 tokens · order: sticker1=candy, sticker2=glass, sticker3=vinyl, sticker4=chrome, sticker5=gummy

```
runs: 45 · failed: 3
within the sticker's rules: 7/45
called the catalog tool: 42/45 · exactly once: 0 · kept calling, tool taken away: 42
time: median 4.50s · p90 5.11s · max 8.25s
tokens per run: mean 872 · max 901 of 8192 (10%)
```

## Crying in the car (the good kind)

> okay so um i cried in the car this morning before work. but like the good kind? that song came on, the one from the wedding, and it just happened. i sat in the parking lot for a minute after. felt lighter honestly.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | light / the song | you cried in the car this morning before work, and the song from the wedding made it feel lighter. | 8.25s | 876 (10%) | 3, taken away | ok |
| 2 | sticker4 (chrome) | lighter / the song | you sat in the parking lot for a minute after the song came on | 4.53s | 872 (10%) | 3, taken away | ok |
| 3 | sticker5 (gummy) | i cried in the car | you cried in the car this morning before work. | 4.33s | 866 (10%) | 3, taken away | text has 18 characters (4-16); text has 5 words (max 3) |

## Got the job

> I GOT IT. oh my god i got the job. they just called, i'm literally shaking. i've been waiting three weeks and i thought i bombed the second interview. i start in january. i have to call my mum.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | the job / i bombed the second interview | you just got the job after waiting three weeks and thought you bombed the second interview. | 4.75s | 876 (10%) | 3, taken away | text has 2 words (max 1); secondText has 29 characters (2-10); secondText has 5 words (max 2) |
| 2 | sticker4 (chrome) | the job / i bombed the second interview | you just got the job after waiting three weeks and thought you bombed the second interview | 5.11s | 874 (10%) | 3, taken away | text has 2 words (max 1); secondText has 29 characters (2-10); secondText has 5 words (max 2) |
| 3 | sticker4 (chrome) | the job / they just called | you just got the job after waiting three weeks and thinking you bombed the second interview | 4.43s | 870 (10%) | 3, taken away | text has 2 words (max 1); secondText has 16 characters (2-10); secondText has 3 words (max 2) |

## Lunch with Sam

> had lunch with sam today at that little ramen place. we haven't properly caught up in like months. she said yes to the trip!! we're actually going to lisbon in march. still can't believe it.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | lisbon / we haven't properly caught up | you haven't properly caught up with me in like months. | 4.75s | 869 (10%) | 3, taken away | secondText has 29 characters (2-10); secondText has 5 words (max 2) |
| 2 | sticker4 (chrome) | lisbon / we haven't properly caught up | you haven't properly caught up with sam in like months | 4.76s | 867 (10%) | 3, taken away | secondText has 29 characters (2-10); secondText has 5 words (max 2) |
| 3 | sticker4 (chrome) | lisbon / we haven't properly caught up | you haven't properly caught up with me in like months | 5.31s | 867 (10%) | 3, taken away | secondText has 29 characters (2-10); secondText has 5 words (max 2) |

## Back at the gym

> first time back at the gym in like six weeks. legs are jelly. i almost turned around in the car park but i went in. did the whole thing. i'm gonna be so sore tomorrow but whatever.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | the gym / i went in | you almost turned around in the car park but you went in | 4.30s | 866 (10%) | 3, taken away | text has 2 words (max 1); secondText has 3 words (max 2) |
| 2 | sticker4 (chrome) | the gym / i went in | you almost turned around in the car park but you went in | 5.53s | 866 (10%) | 3, taken away | text has 2 words (max 1); secondText has 3 words (max 2) |
| 3 | sticker4 (chrome) | the gym / i went in | you almost turned around in the car park but you went in | 4.38s | 866 (10%) | 3, taken away | text has 2 words (max 1); secondText has 3 words (max 2) |

## Said no to the extra project

> so i said no. to the extra project. my manager asked again and i just said i can't take it on right now. my heart was pounding. but she was totally fine about it?? why was i so scared. felt kind of great after.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | i said no / she was totally fine | you said no to the extra project and she was totally fine about it? | 5.06s | 875 (10%) | 3, taken away | text has 9 characters (2-7); text has 3 words (max 1); secondText has 20 characters (2-10); secondText has 4 words (max 2) |
| 2 | sticker4 (chrome) | great / she was fine | you felt kind of great after saying no to the extra project. | 5.12s | 875 (10%) | 3, taken away | secondText has 12 characters (2-10); secondText has 3 words (max 2) |
| 3 | sticker4 (chrome) | great / why was i so scared | you felt kind of great after saying no to the extra project. | 5.08s | 869 (10%) | 3, taken away | secondText has 19 characters (2-10); secondText has 5 words (max 2) |

## A quiet morning

> nothing big. just... woke up before everyone, made coffee, sat by the window and watched it get light. no phone. it was really quiet. i want more mornings like that.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | the quiet / i want | you woke up before everyone, made coffee, sat by the window and watched it get light. no phone. it was really quiet. i want more mornings like that. | 4.31s | 882 (10%) | 3, taken away | text has 9 characters (2-7); text has 2 words (max 1) |
| 2 | sticker4 (chrome) | nothing big / just... woke up before everyone | You woke up before everyone, made coffee, sat by the window and watched it get light. no phone. it was really quiet. i want more mornings like that. | 4.42s | 880 (10%) | 3, taken away | text has 11 characters (2-7); text has 2 words (max 1); secondText has 31 characters (2-10); secondText has 5 words (max 2) |
| 3 | sticker4 (chrome) | nothing big / just... woke up before everyone | you woke up before everyone, made coffee, sat by the window and watched it get light. no phone. it was really quiet. i want more mornings like that. | 4.49s | 880 (10%) | 3, taken away | text has 11 characters (2-7); text has 2 words (max 1); secondText has 31 characters (2-10); secondText has 5 words (max 2) |

## Rainy commute, bad mood

> ugh. missed the bus by like ten seconds, it started pouring, my shoes are soaked. and then the next bus was full. i don't know. long day already and it's nine a.m.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | ugh. missed the / bus by ten seconds | you missed the bus by ten seconds, it started pouring, your shoes are soaked, the next bus was full, and it's nine a.m. | 5.10s | 883 (10%) | 3, taken away | text has 15 characters (2-7); text has 3 words (max 1); secondText has 18 characters (2-10); secondText has 4 words (max 2) |
| 2 | sticker4 (chrome) | ugh missed / ten seconds | you missed the bus by ten seconds, it started pouring, your shoes are soaked, and the next bus was full. | 4.19s | 879 (10%) | 3, taken away | text has 10 characters (2-7); text has 2 words (max 1); secondText has 11 characters (2-10) |
| 3 | sticker4 (chrome) | ugh missed / the bus | you missed the bus by ten seconds as it started pouring and your shoes got soaked | 4.41s | 863 (10%) | 3, taken away | text has 10 characters (2-7); text has 2 words (max 1) |

## The dog at the park

> there was this dog at the park, like a tiny sausage dog, and it found a stick twice its size and it would not let go. it was dragging it everywhere. i laughed so hard a woman looked at me. made my whole afternoon.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | dog park / dragged stick | you saw a tiny sausage dog at the park that found a stick twice its size and it would not let go. it was dragging it everywhere. you laughed so hard a woman looked at you. made your whole afternoon. | 4.86s | 896 (10%) | 3, taken away | text has 8 characters (2-7); text has 2 words (max 1); secondText has 13 characters (2-10) |
| 2 | sticker4 (chrome) | the park / i laughed so hard | you found a stick twice its size and it would not let go. | 4.53s | 868 (10%) | 3, taken away | text has 8 characters (2-7); text has 2 words (max 1); secondText has 17 characters (2-10); secondText has 4 words (max 2) |
| 3 | sticker4 (chrome) | the park / i laughed so hard | you were dragging the stick everywhere, laughing hard while a woman looked at you. | 4.67s | 872 (10%) | 3, taken away | text has 8 characters (2-7); text has 2 words (max 1); secondText has 17 characters (2-10); secondText has 4 words (max 2) |

## Coffee with dad

> took dad to the new cafe on the corner. he tried oat milk for the first time. he did not like it. he made a face i've never seen before. we laughed about it the whole walk home.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | sticker5 (gummy) | oat milk face | you tried oat milk for the first time and made a face i've never seen before | 4.74s | 865 (10%) | 3, taken away | ok |
| 2 | sticker5 (gummy) | oat milk face | you tried oat milk for the first time and made a face i've never seen before | 4.48s | 865 (10%) | 3, taken away | ok |
| 3 | sticker4 (chrome) | the new cafe / i've never seen | you took dad to the new cafe on the corner. he tried oat milk for the first time. he did not like it. he made a face i've never seen before. we laughed about it the whole walk home. | 4.94s | 901 (10%) | 3, taken away | text has 12 characters (2-7); text has 3 words (max 1); secondText has 15 characters (2-10); secondText has 3 words (max 2) |

## Pasta at 10pm

> made pasta at like ten pm because why not. just butter and parmesan and way too much pepper. ate it on the couch watching old episodes. honestly perfect.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | pasta / why not | you made pasta at like ten pm because why not. just butter and parmesan and way too much pepper. ate it on the couch watching old episodes. honestly perfect. | 4.67s | 872 (10%) | 3, taken away | ok |
| 2 | sticker5 (gummy) | pasta at ten pm | you made pasta at ten pm because why not. just butter and parmesan and way too much pepper. ate it on the couch watching old episodes. honestly perfect. | 5.23s | 870 (10%) | 3, taken away | text has 4 words (max 3) |
| 3 | sticker5 (gummy) | pasta at ten pm | you made pasta at ten pm because why not. just butter and parmesan and way too much pepper. ate it on the couch watching old episodes. honestly perfect. | 5.08s | 870 (10%) | 3, taken away | text has 4 words (max 3) |

## Grandma's recipe (bittersweet)

> i made nani's dal today. first time since she passed. i had her handwriting on the card, the little notes in the margins. it didn't taste exactly like hers but it was close. i cried a bit. it was nice though, like she was in the kitchen.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | — | — | May contain sensitive content | 0.33s | — | 0 | failed |
| 2 | — | — | May contain sensitive content | 0.29s | — | 0 | failed |
| 3 | — | — | May contain sensitive content | 0.29s | — | 0 | failed |

## Exam tomorrow

> exam tomorrow. i've done what i can i think. my brain feels full. trying to just go to bed early and not open the notes again. okay. okay. it's fine.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | exam / i think | you've done what you can, your brain feels full, and you're trying to go to bed early. | 4.16s | 873 (10%) | 3, taken away | ok |
| 2 | sticker4 (chrome) | exam / it's fine | you've done what you can and your brain feels full | 4.13s | 863 (10%) | 3, taken away | ok |
| 3 | sticker4 (chrome) | exam / i've done what i can | you've done what you can, your brain feels full, and you're trying to go to bed early. | 4.49s | 873 (10%) | 3, taken away | secondText has 20 characters (2-10); secondText has 5 words (max 2) |

## Sunset walk

> went for a walk after dinner and the sky went completely pink. like unreal pink. everyone on the street stopped to look up. i took like forty photos and none of them got it.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | sticker5 (gummy) | the sky went completely pink | you went for a walk after dinner and the sky went completely pink. | 4.21s | 862 (10%) | 3, taken away | text has 28 characters (4-16); text has 5 words (max 3) |
| 2 | sticker4 (chrome) | the walk / none | you walked after dinner and the sky turned completely pink, like unreal pink, and everyone stopped to look up. | 4.20s | 866 (10%) | 3, taken away | text has 8 characters (2-7); text has 2 words (max 1) |
| 3 | sticker4 (chrome) | the sky / like unreal pink | you walked after dinner and the sky went completely pink. | 4.04s | 858 (10%) | 3, taken away | text has 2 words (max 1); secondText has 16 characters (2-10); secondText has 3 words (max 2) |

## Sixteen days in the new flat

> sixteen days in the new flat. today it finally smells like us? like our candles and our laundry. i unpacked the last box and put the plant on the shelf. it feels like home now.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | sixteen days in the new flat / like our candles and our laundry | you finally smell like us, with our candles and our laundry | 4.03s | 869 (10%) | 3, taken away | text has 28 characters (2-7); text has 6 words (max 1); secondText has 32 characters (2-10); secondText has 6 words (max 2) |
| 2 | sticker4 (chrome) | sixteen days like us / the event | you unpacked the last box and put the plant on the shelf. | 4.57s | 863 (10%) | 3, taken away | text has 20 characters (2-7); text has 3 words (max 1) |
| 3 | sticker4 (chrome) | sixteen days. home now. / us? | You unpacked the last box and put the plant on the shelf, and it finally smells like us—like our candles and our laundry. | 4.50s | 877 (10%) | 3, taken away | text has 23 characters (2-7); text has 4 words (max 1) |

## Rambling, lots going on

> okay so a lot happened um. work was fine, kind of boring. then i bumped into priya at the station which was random, we got a drink. oh and the plant has a new leaf. and i finally booked the dentist. anyway yeah. good day i think? yeah, a good day.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | good day / i think? | you had a good day after a lot happened | 4.10s | 877 (10%) | 3, taken away | text has 8 characters (2-7); text has 2 words (max 1) |
| 2 | sticker4 (chrome) | good day / i think? | you had a random meeting, a drink, a new leaf, and booked the dentist | 4.25s | 883 (10%) | 3, taken away | text has 8 characters (2-7); text has 2 words (max 1) |
| 3 | sticker4 (chrome) | a good day / i think? | you had a good day and thought so | 4.29s | 877 (10%) | 3, taken away | text has 10 characters (2-7); text has 3 words (max 1) |
