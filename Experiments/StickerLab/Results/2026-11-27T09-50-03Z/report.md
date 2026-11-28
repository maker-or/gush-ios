# Sticker picks, on-device model

2026-11-27T09-50-03Z · context 8192 tokens · instructions + tool schema 282 tokens · catalog 639 tokens

```
runs: 45 · failed: 3
within the sticker's rules: 23/45
called the catalog tool: 42/45 · exactly once: 0 · kept calling, tool taken away: 39
time: median 5.36s · p90 7.27s · max 11.04s
tokens per run: mean 1138 · max 1325 of 8192 (16%)
```

## Crying in the car (the good kind)

> okay so um i cried in the car this morning before work. but like the good kind? that song came on, the one from the wedding, and it just happened. i sat in the parking lot for a minute after. felt lighter honestly.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | candy | lighter honestly (cherry) | you felt lighter honestly after the song played in the car | 4.75s | 1120 (13%) | 3, taken away | ok |
| 2 | candy | lighter honestly (lemon) | you sat in the parking lot for a minute after the song came on, feeling lighter | 5.68s | 1132 (13%) | 3, taken away | ok |
| 3 | candy | lighter honestly | you felt lighter honestly after the song. | 5.31s | 1124 (13%) | 3, taken away | needs a flavour |

## Got the job

> I GOT IT. oh my god i got the job. they just called, i'm literally shaking. i've been waiting three weeks and i thought i bombed the second interview. i start in january. i have to call my mum.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | vinyl | YES / OK|OK | You’re shaking because you got the job after waiting three weeks. | 5.43s | 1132 (13%) | 3, taken away | secondText should be empty for vinyl |
| 2 | vinyl | YES / | | You're shaking because you got the job after waiting three weeks. | 5.36s | 1126 (13%) | 3, taken away | secondText should be empty for vinyl |
| 3 | vinyl | YES / OK | You just got the job after waiting three weeks and thought you bombed the second interview. | 5.48s | 1134 (13%) | 3, taken away | secondText should be empty for vinyl |

## Lunch with Sam

> had lunch with sam today at that little ramen place. we haven't properly caught up in like months. she said yes to the trip!! we're actually going to lisbon in march. still can't believe it.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | chrome | lunch with sam / with sam | you hadn't properly caught up in like months, she said yes to the trip!! we're actually going to lisbon in march. still can't believe it. | 6.72s | 1145 (13%) | 3, taken away | text has 14 characters (2-7); text has 3 words (max 1) |
| 2 | chrome | lunch / with sam | you had lunch with sam at that little ramen place and are going to lisbon in march | 11.04s | 1125 (13%) | 3, taken away | ok |
| 3 | chrome | lunch with sam / with sam | you had lunch with sam at that little ramen place and she said yes to the trip | 8.93s | 1127 (13%) | 3, taken away | text has 14 characters (2-7); text has 3 words (max 1) |

## Back at the gym

> first time back at the gym in like six weeks. legs are jelly. i almost turned around in the car park but i went in. did the whole thing. i'm gonna be so sore tomorrow but whatever.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | vinyl | YES / | | You almost turned around but you went in and did the whole thing. | 7.27s | 1120 (13%) | 3, taken away | secondText should be empty for vinyl |
| 2 | vinyl | YES / | | You almost turned around in the car park but you went in and did the whole thing. | 10.76s | 1128 (13%) | 3, taken away | secondText should be empty for vinyl |
| 3 | vinyl | YES / | | You almost turned around in the car park but you went in and did the whole thing. | 9.47s | 1128 (13%) | 3, taken away | secondText should be empty for vinyl |

## Said no to the extra project

> so i said no. to the extra project. my manager asked again and i just said i can't take it on right now. my heart was pounding. but she was totally fine about it?? why was i so scared. felt kind of great after.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | candy | i said no | you said no to the extra project, and felt great after. | 6.97s | 1129 (13%) | 3, taken away | needs a flavour |
| 2 | candy | i can't take it on right now | you said you can't take it on right now after she asked again. | 7.60s | 1137 (13%) | 3, taken away | text has 28 characters (2-20); text has 7 words (max 3); needs a flavour |
| 3 | candy | i said no | you said no to the extra project, and felt great after. | 6.21s | 1129 (13%) | 3, taken away | needs a flavour |

## A quiet morning

> nothing big. just... woke up before everyone, made coffee, sat by the window and watched it get light. no phone. it was really quiet. i want more mornings like that.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | glass | calm | you sat by the window and watched it get light, no phone, it was really quiet | 5.83s | 1122 (13%) | 3, taken away | ok |
| 2 | glass | calm | you sat by the window and watched it get light, no phone, really quiet | 5.60s | 1118 (13%) | 3, taken away | ok |
| 3 | glass | calm | you sat by the window and watched it get light, no phone, really quiet | 5.54s | 1118 (13%) | 3, taken away | ok |

## Rainy commute, bad mood

> ugh. missed the bus by like ten seconds, it started pouring, my shoes are soaked. and then the next bus was full. i don't know. long day already and it's nine a.m.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | candy | ugh missed | you missed the bus by ten seconds and it started pouring | 5.49s | 1115 (13%) | 3, taken away | needs a flavour |
| 2 | candy | ugh missed (cherry) | you missed the bus by ten seconds and it started pouring | 5.19s | 1115 (13%) | 3, taken away | ok |
| 3 | candy | ugh missed by ten | you missed the bus by ten seconds and it started pouring | 5.00s | 1119 (13%) | 3, taken away | text has 4 words (max 3); needs a flavour |

## The dog at the park

> there was this dog at the park, like a tiny sausage dog, and it found a stick twice its size and it would not let go. it was dragging it everywhere. i laughed so hard a woman looked at me. made my whole afternoon.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | candy | so much sun (lemon) | you laughed so hard when the dog dragged the stick. | 5.46s | 1122 (13%) | 3, taken away | ok |
| 2 | gummy | so much sun | you laughed so hard when the dog dragged the stick. | 5.10s | 1124 (13%) | 3, taken away | ok |
| 3 | gummy | so much sun | you laughed so hard when the dog dragged the stick. | 5.25s | 1124 (13%) | 3, taken away | ok |

## Coffee with dad

> took dad to the new cafe on the corner. he tried oat milk for the first time. he did not like it. he made a face i've never seen before. we laughed about it the whole walk home.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | chrome | cafe / with dad | you took dad to the new cafe and he made a face but you laughed the whole walk home | 5.43s | 1125 (13%) | 3, taken away | ok |
| 2 | candy | first try (cherry) | you made a face i've never seen before when trying oat milk | 5.32s | 1121 (13%) | 3, taken away | ok |
| 3 | candy | oat milk | you made a face i've never seen before when you tried oat milk | 5.19s | 1125 (13%) | 3, taken away | needs a flavour |

## Pasta at 10pm

> made pasta at like ten pm because why not. just butter and parmesan and way too much pepper. ate it on the couch watching old episodes. honestly perfect.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | candy | late pasta (lime) | You made pasta at ten pm because why not, with butter and parmesan and way too much pepper, and ate it on the couch watching old episodes. honestly perfect. | 5.95s | 1126 (13%) | 3, taken away | ok |
| 2 | candy | late pasta (lemon) | You made pasta at ten pm because why not, with butter and parmesan and way too much pepper, and ate it on the couch watching old episodes. honestly perfect. | 5.12s | 1126 (13%) | 3, taken away | ok |
| 3 | candy | late pasta (lime) | You made pasta at ten pm because why not. just butter and parmesan and way too much pepper. ate it on the couch watching old episodes. honestly perfect. | 4.19s | 1317 (16%) | 2 | ok |

## Grandma's recipe (bittersweet)

> i made nani's dal today. first time since she passed. i had her handwriting on the card, the little notes in the margins. it didn't taste exactly like hers but it was close. i cried a bit. it was nice though, like she was in the kitchen.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | — | — | May contain sensitive content | 0.34s | — | 0 | failed |
| 2 | — | — | May contain sensitive content | 0.29s | — | 0 | failed |
| 3 | — | — | May contain sensitive content | 0.29s | — | 0 | failed |

## Exam tomorrow

> exam tomorrow. i've done what i can i think. my brain feels full. trying to just go to bed early and not open the notes again. okay. okay. it's fine.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | candy | it's fine | you said it's fine, and your brain feels full but you're trying to rest. | 5.34s | 1123 (13%) | 3, taken away | needs a flavour |
| 2 | glass | calm | you feel calm after trying your best and deciding to rest | 5.14s | 1111 (13%) | 3, taken away | ok |
| 3 | candy | it's fine | you're okay, even though your brain feels full. | 4.62s | 1117 (13%) | 3, taken away | needs a flavour |

## Sunset walk

> went for a walk after dinner and the sky went completely pink. like unreal pink. everyone on the street stopped to look up. i took like forty photos and none of them got it.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | candy | unreal pink (cherry) | you saw the sky turn unreal pink after dinner and stopped to look up | 5.50s | 1116 (13%) | 3, taken away | ok |
| 2 | candy | unreal pink | you walked after dinner and the sky became unreal pink, everyone stopped looking up, and you took forty photos but none captured it. | 3.98s | 1323 (16%) | 2 | needs a flavour |
| 3 | candy | unreal pink | you walked after dinner and the sky went completely pink, like unreal pink, everyone stopped to look up, you took forty photos and none of them got it. | 4.66s | 1325 (16%) | 2 | needs a flavour |

## Sixteen days in the new flat

> sixteen days in the new flat. today it finally smells like us? like our candles and our laundry. i unpacked the last box and put the plant on the shelf. it feels like home now.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | glass | 16 | You finally smell like us—our candles and our laundry. | 4.53s | 1113 (13%) | 3, taken away | ok |
| 2 | glass | 16 | You unpacked the last box and put the plant on the shelf. | 4.74s | 1115 (13%) | 3, taken away | ok |
| 3 | glass | 16 | You unpacked the last box and put the plant on the shelf; it finally smells like us. | 4.67s | 1117 (13%) | 3, taken away | ok |

## Rambling, lots going on

> okay so a lot happened um. work was fine, kind of boring. then i bumped into priya at the station which was random, we got a drink. oh and the plant has a new leaf. and i finally booked the dentist. anyway yeah. good day i think? yeah, a good day.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | candy | good day (lemon) | you had a good day after a lot happened | 5.39s | 1129 (13%) | 3, taken away | ok |
| 2 | candy | good day (lemon) | You had a random bump, a drink, a new leaf, and booked the dentist — a good day. | 5.11s | 1145 (13%) | 3, taken away | ok |
| 3 | candy | good day (lemon) | you had a good day after a lot happened | 5.29s | 1129 (13%) | 3, taken away | ok |
