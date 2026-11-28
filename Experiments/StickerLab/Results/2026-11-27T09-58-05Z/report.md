# Sticker picks, on-device model

2026-11-27T09-58-05Z · context 8192 tokens · instructions + tool schema 282 tokens · catalog 399 tokens

```
runs: 45 · failed: 3
within the sticker's rules: 3/45
called the catalog tool: 42/45 · exactly once: 0 · kept calling, tool taken away: 37
time: median 4.18s · p90 4.66s · max 5.19s
tokens per run: mean 909 · max 1083 of 8192 (13%)
```

## Crying in the car (the good kind)

> okay so um i cried in the car this morning before work. but like the good kind? that song came on, the one from the wedding, and it just happened. i sat in the parking lot for a minute after. felt lighter honestly.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | candy | i felt lighter | you cried in the car this morning before work, and the song from the wedding just happened. | 5.19s | 888 (10%) | 3, taken away | needs a flavour |
| 2 | candy | lightened | you felt lighter after the song played in the car | 4.52s | 878 (10%) | 3, taken away | needs a flavour |
| 3 | candy | i cried | you cried in the car this morning before work. | 4.26s | 878 (10%) | 3, taken away | needs a flavour |

## Got the job

> I GOT IT. oh my god i got the job. they just called, i'm literally shaking. i've been waiting three weeks and i thought i bombed the second interview. i start in january. i have to call my mum.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | candy | i got it | you just got the job after waiting three weeks and thinking you bombed the second interview. | 4.22s | 894 (10%) | 3, taken away | needs a flavour |
| 2 | chrome | I GOT IT / they just called | You’re shaking because you finally got the job after waiting three weeks. | 3.35s | 1080 (13%) | 2 | text has 8 characters (2-7); text has 3 words (max 1); text should be lowercase; secondText has 16 characters (2-10); secondText has 3 words (max 2) |
| 3 | gummy | i got the job | you got the job after waiting three weeks and thinking you bombed the second interview. | 4.38s | 886 (10%) | 3, taken away | text has 4 words (max 3) |

## Lunch with Sam

> had lunch with sam today at that little ramen place. we haven't properly caught up in like months. she said yes to the trip!! we're actually going to lisbon in march. still can't believe it.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | candy | sam said yes to the trip | sam said yes to the trip!! we're actually going to lisbon in march. still can't believe it. | 4.66s | 893 (10%) | 3, taken away | text has 24 characters (2-20); text has 6 words (max 3); needs a flavour |
| 2 | candy | sam said yes | you haven't properly caught up in like months. | 3.86s | 879 (10%) | 3, taken away | needs a flavour |
| 3 | candy | sam said yes | you hadn't properly caught up in like months. | 3.86s | 879 (10%) | 3, taken away | needs a flavour |

## Back at the gym

> first time back at the gym in like six weeks. legs are jelly. i almost turned around in the car park but i went in. did the whole thing. i'm gonna be so sore tomorrow but whatever.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | candy | legs are jelly | You almost turned around in the car park but you went in. | 4.04s | 880 (10%) | 3, taken away | needs a flavour |
| 2 | candy | legs are jelly | you almost turned around in the car park but you went in | 3.97s | 878 (10%) | 3, taken away | needs a flavour |
| 3 | gummy | legs are jelly | You almost turned around in the car park but you went in. | 4.02s | 882 (10%) | 3, taken away | ok |

## Said no to the extra project

> so i said no. to the extra project. my manager asked again and i just said i can't take it on right now. my heart was pounding. but she was totally fine about it?? why was i so scared. felt kind of great after.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | gummy | i said no to the extra project | you said no to the extra project, your heart was pounding, she was fine, you felt great. | 4.52s | 905 (11%) | 3, taken away | text has 30 characters (4-16); text has 7 words (max 3) |
| 2 | gummy | i said no to the extra project | you said no to the extra project and felt great after | 4.46s | 895 (10%) | 3, taken away | text has 30 characters (4-16); text has 7 words (max 3) |
| 3 | gummy | i said no to the extra project | you said no to the extra project and felt great after. | 5.16s | 897 (10%) | 3, taken away | text has 30 characters (4-16); text has 7 words (max 3) |

## A quiet morning

> nothing big. just... woke up before everyone, made coffee, sat by the window and watched it get light. no phone. it was really quiet. i want more mornings like that.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | candy | nothing big | you woke up before everyone, made coffee, sat by the window and watched it get light. no phone. it was really quiet. i want more mornings like that. | 4.21s | 894 (10%) | 3, taken away | needs a flavour |
| 2 | candy | nothing big | you woke up before everyone, made coffee, sat by the window and watched it get light. no phone. it was really quiet. | 4.14s | 890 (10%) | 3, taken away | needs a flavour |
| 3 | candy | nothing big | you woke up before everyone, made coffee, sat by the window and watched it get light. no phone. it was really quiet. i want more mornings like that. | 4.10s | 894 (10%) | 3, taken away | needs a flavour |

## Rainy commute, bad mood

> ugh. missed the bus by like ten seconds, it started pouring, my shoes are soaked. and then the next bus was full. i don't know. long day already and it's nine a.m.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | candy | ugh missed | You missed the bus by ten seconds, it started pouring, your shoes are soaked, the next bus was full, and it's a long day at nine a.m. | 5.04s | 905 (11%) | 3, taken away | needs a flavour |
| 2 | candy | ugh missed | You missed the bus by ten seconds, it started pouring, your shoes are soaked, and the next bus was full. | 4.07s | 891 (10%) | 3, taken away | needs a flavour |
| 3 | candy | ugh missed | You missed the bus by ten seconds, it started pouring, your shoes are soaked, and the next bus was full. | 4.01s | 891 (10%) | 3, taken away | needs a flavour |

## The dog at the park

> there was this dog at the park, like a tiny sausage dog, and it found a stick twice its size and it would not let go. it was dragging it everywhere. i laughed so hard a woman looked at me. made my whole afternoon.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | candy | tiny sausage | you saw a tiny sausage dog at the park that found a stick twice its size and would not let go | 4.22s | 890 (10%) | 3, taken away | needs a flavour |
| 2 | candy | tiny sausage | you saw a tiny sausage dog at the park that found a stick twice its size and would not let go | 4.17s | 890 (10%) | 3, taken away | needs a flavour |
| 3 | gummy | tiny sausage dog found stick twice its size | you found a stick twice its size while dragging it everywhere | 4.32s | 894 (10%) | 3, taken away | text has 43 characters (4-16); text has 8 words (max 3) |

## Coffee with dad

> took dad to the new cafe on the corner. he tried oat milk for the first time. he did not like it. he made a face i've never seen before. we laughed about it the whole walk home.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | gummy | oat milk did not like | you made a face i've never seen before when you tried oat milk | 4.25s | 883 (10%) | 3, taken away | text has 21 characters (4-16); text has 5 words (max 3) |
| 2 | gummy | oat milk did not like it | you tried oat milk for the first time and made a face i've never seen before | 4.34s | 891 (10%) | 3, taken away | text has 24 characters (4-16); text has 6 words (max 3) |
| 3 | chrome | dad / made a face | you took dad to the new cafe on the corner and he made a face. | 3.16s | 1072 (13%) | 2 | secondText has 11 characters (2-10); secondText has 3 words (max 2) |

## Pasta at 10pm

> made pasta at like ten pm because why not. just butter and parmesan and way too much pepper. ate it on the couch watching old episodes. honestly perfect.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | candy | pasta, couch, old | you made pasta at ten pm, ate it on the couch, and watched old episodes. | 3.46s | 1069 (13%) | 2 | needs a flavour |
| 2 | gummy | pasta at ten pm because why not | you made pasta at ten pm because why not | 5.01s | 870 (10%) | 3, taken away | text has 31 characters (4-16); text has 7 words (max 3) |
| 3 | gummy | pasta at ten pm because why not | you made pasta at ten pm because why not | 4.26s | 870 (10%) | 3, taken away | text has 31 characters (4-16); text has 7 words (max 3) |

## Grandma's recipe (bittersweet)

> i made nani's dal today. first time since she passed. i had her handwriting on the card, the little notes in the margins. it didn't taste exactly like hers but it was close. i cried a bit. it was nice though, like she was in the kitchen.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | — | — | May contain sensitive content | 0.30s | — | 0 | failed |
| 2 | — | — | May contain sensitive content | 0.28s | — | 0 | failed |
| 3 | — | — | May contain sensitive content | 0.28s | — | 0 | failed |

## Exam tomorrow

> exam tomorrow. i've done what i can i think. my brain feels full. trying to just go to bed early and not open the notes again. okay. okay. it's fine.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | candy | i've done what i can | you've done what you can, but your brain feels full and you're trying to go to bed early. | 4.54s | 887 (10%) | 3, taken away | text has 5 words (max 3); needs a flavour |
| 2 | candy | i've done what i can | you've done what you can and your brain feels full | 4.09s | 883 (10%) | 3, taken away | text has 5 words (max 3); needs a flavour |
| 3 | candy | i've done what i can | you've done what you can, your brain feels full, and you're trying to go to bed early. | 4.26s | 887 (10%) | 3, taken away | text has 5 words (max 3); needs a flavour |

## Sunset walk

> went for a walk after dinner and the sky went completely pink. like unreal pink. everyone on the street stopped to look up. i took like forty photos and none of them got it.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | chrome | pink / sky | you walked after dinner and the sky turned unreal pink, stopping everyone to look up while you took forty photos and none captured it. | 3.54s | 1083 (13%) | 2 | ok |
| 2 | candy | unreal pink | you walked after dinner and the sky went completely pink | 3.93s | 868 (10%) | 3, taken away | needs a flavour |
| 3 | chrome | pink / sky | You walked after dinner and the sky turned unreal pink, stopping everyone. | 3.28s | 1069 (13%) | 2 | ok |

## Sixteen days in the new flat

> sixteen days in the new flat. today it finally smells like us? like our candles and our laundry. i unpacked the last box and put the plant on the shelf. it feels like home now.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | gummy | sixteen days in the new flat. today it finally smells like us? | you unpacked the last box and put the plant on the shelf. it feels like home now. | 4.18s | 893 (10%) | 3, taken away | text has 62 characters (4-16); text has 12 words (max 3) |
| 2 | gummy | sixteen days in the new flat. today it finally smells like us? | you unpacked the last box and put the plant on the shelf. | 4.97s | 891 (10%) | 3, taken away | text has 62 characters (4-16); text has 12 words (max 3) |
| 3 | candy | it finally smells like us | You unpacked the last box and put the plant on the shelf. it feels like home now. | 4.01s | 883 (10%) | 3, taken away | text has 25 characters (2-20); text has 5 words (max 3); needs a flavour |

## Rambling, lots going on

> okay so a lot happened um. work was fine, kind of boring. then i bumped into priya at the station which was random, we got a drink. oh and the plant has a new leaf. and i finally booked the dentist. anyway yeah. good day i think? yeah, a good day.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | candy | a good day | you had a good day after a lot happened | 4.03s | 891 (10%) | 3, taken away | needs a flavour |
| 2 | candy | a good day | you had a good day after a lot happened | 3.96s | 891 (10%) | 3, taken away | needs a flavour |
| 3 | candy | a good day | you had a good day after a lot happened | 4.30s | 891 (10%) | 3, taken away | needs a flavour |
