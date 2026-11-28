# Sticker picks, on-device model (glass and vinyl limits widened)

2026-11-27T10-27-20Z · context 8192 tokens · instructions + tool schema 282 tokens · catalog 360 tokens

```
runs: 45 · failed: 3
within the sticker's rules: 4/45
called the catalog tool: 42/45 · exactly once: 0 · kept calling, tool taken away: 38
time: median 4.21s · p90 4.70s · max 6.81s
tokens per run: mean 868 · max 1063 of 8192 (12%)
```

## Crying in the car (the good kind)

> okay so um i cried in the car this morning before work. but like the good kind? that song came on, the one from the wedding, and it just happened. i sat in the parking lot for a minute after. felt lighter honestly.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | candy | i felt lighter | you cried in the car before work and the song from the wedding made it better | 6.81s | 853 (10%) | 3, taken away | needs a flavour |
| 2 | candy | i felt lighter | you cried in the car this morning before work. but like the good kind? that song came on, the one from the wedding, and it just happened. | 4.22s | 865 (10%) | 3, taken away | needs a flavour |
| 3 | candy | i felt lighter | you cried in the car before work and the song from the wedding made it better | 4.16s | 853 (10%) | 3, taken away | needs a flavour |

## Got the job

> I GOT IT. oh my god i got the job. they just called, i'm literally shaking. i've been waiting three weeks and i thought i bombed the second interview. i start in january. i have to call my mum.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | candy | i got the job (lime) | you just got the job after waiting three weeks and thinking you bombed the second interview. | 4.09s | 847 (10%) | 3, taken away | text has 4 words (max 3) |
| 2 | candy | i got the job | you just got the job after waiting three weeks and thinking you bombed the second interview. | 4.65s | 847 (10%) | 3, taken away | text has 4 words (max 3); needs a flavour |
| 3 | candy | i got the job | you just got the job after waiting three weeks and thought you bombed the second interview. | 4.23s | 847 (10%) | 3, taken away | text has 4 words (max 3); needs a flavour |

## Lunch with Sam

> had lunch with sam today at that little ramen place. we haven't properly caught up in like months. she said yes to the trip!! we're actually going to lisbon in march. still can't believe it.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | candy | sam said yes | you hadn't properly caught up in like months. | 4.16s | 840 (10%) | 3, taken away | needs a flavour |
| 2 | candy | sam said yes to the trip | you hadn't properly caught up in like months. | 4.27s | 846 (10%) | 3, taken away | text has 24 characters (2-20); text has 6 words (max 3); needs a flavour |
| 3 | candy | sam said yes to the trip (cherry) | you hadn't properly caught up in like months. | 4.06s | 846 (10%) | 3, taken away | text has 24 characters (2-20); text has 6 words (max 3) |

## Back at the gym

> first time back at the gym in like six weeks. legs are jelly. i almost turned around in the car park but i went in. did the whole thing. i'm gonna be so sore tomorrow but whatever.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | candy | legs are jelly | You almost turned around in the car park but you went in. | 3.96s | 841 (10%) | 3, taken away | needs a flavour |
| 2 | candy | legs are jelly (lime) | you almost turned around in the car park but you went in | 4.08s | 839 (10%) | 3, taken away | ok |
| 3 | candy | legs are jelly | You almost turned around in the car park but you went in. | 3.95s | 841 (10%) | 3, taken away | needs a flavour |

## Said no to the extra project

> so i said no. to the extra project. my manager asked again and i just said i can't take it on right now. my heart was pounding. but she was totally fine about it?? why was i so scared. felt kind of great after.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | candy | no. i can't take it on | you felt scared after the manager asked again. | 3.39s | 1051 (12%) | 2 | text has 22 characters (2-20); text has 6 words (max 3); needs a flavour |
| 2 | chrome | no. i can't / she was fine | you said no to the extra project and felt great after she was fine. | 4.97s | 858 (10%) | 3, taken away | text has 11 characters (2-7); text has 3 words (max 1); secondText has 12 characters (2-10); secondText has 3 words (max 2) |
| 3 | candy | i said no | you felt relieved after saying no to the extra project. | 2.99s | 1033 (12%) | 2 | needs a flavour |

## A quiet morning

> nothing big. just... woke up before everyone, made coffee, sat by the window and watched it get light. no phone. it was really quiet. i want more mornings like that.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | candy | nothing big | you woke up before everyone, made coffee, sat by the window and watched it get light. no phone. it was really quiet. | 4.06s | 851 (10%) | 3, taken away | needs a flavour |
| 2 | candy | nothing big | you woke up before everyone, made coffee, sat by the window and watched it get light. no phone. it was really quiet. i want more mornings like that. | 4.22s | 855 (10%) | 3, taken away | needs a flavour |
| 3 | candy | nothing big | you woke up before everyone, made coffee, sat by the window and watched it get light. no phone. it was really quiet. | 4.00s | 851 (10%) | 3, taken away | needs a flavour |

## Rainy commute, bad mood

> ugh. missed the bus by like ten seconds, it started pouring, my shoes are soaked. and then the next bus was full. i don't know. long day already and it's nine a.m.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | candy | ugh missed by ten | you missed the bus by ten seconds, it started pouring, your shoes are soaked, the next bus was full, it's nine a.m. | 4.21s | 860 (10%) | 3, taken away | text has 4 words (max 3); needs a flavour |
| 2 | candy | ugh missed by ten | you missed the bus by ten seconds, it started pouring, your shoes are soaked, the next bus was full, it's a long day already at nine a.m. | 4.44s | 870 (10%) | 3, taken away | text has 4 words (max 3); needs a flavour |
| 3 | candy | ugh. missed by ten | you missed the bus by ten seconds and your shoes are soaked | 3.85s | 844 (10%) | 3, taken away | text has 4 words (max 3); needs a flavour |

## The dog at the park

> there was this dog at the park, like a tiny sausage dog, and it found a stick twice its size and it would not let go. it was dragging it everywhere. i laughed so hard a woman looked at me. made my whole afternoon.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | gummy | tiny sausage dog found stick | you saw a tiny sausage dog at the park who found a stick twice its size and would not let go | 4.21s | 859 (10%) | 3, taken away | text has 28 characters (4-16); text has 5 words (max 3) |
| 2 | gummy | tiny sausage dog found stick | you saw a tiny sausage dog at the park who found a stick twice its size and would not let go. | 4.27s | 861 (10%) | 3, taken away | text has 28 characters (4-16); text has 5 words (max 3) |
| 3 | candy | tiny sausage dog found stick | you saw a tiny sausage dog at the park who found a stick twice its size and would not let go. | 4.26s | 859 (10%) | 3, taken away | text has 28 characters (2-20); text has 5 words (max 3); needs a flavour |

## Coffee with dad

> took dad to the new cafe on the corner. he tried oat milk for the first time. he did not like it. he made a face i've never seen before. we laughed about it the whole walk home.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | candy | oat milk did not like (lime) | you tried oat milk for the first time and did not like it, making a face i've never seen before. | 4.24s | 860 (10%) | 3, taken away | text has 21 characters (2-20); text has 5 words (max 3) |
| 2 | candy | oat milk did not like | you tried oat milk for the first time and did not like it, making a face i've never seen before. | 4.41s | 860 (10%) | 3, taken away | text has 21 characters (2-20); text has 5 words (max 3); needs a flavour |
| 3 | chrome | dad made a face / i made a face too | dad made a face after trying oat milk on the new cafe corner. | 3.73s | 1063 (12%) | 2 | text has 15 characters (2-7); text has 4 words (max 1); secondText has 17 characters (2-10); secondText has 5 words (max 2) |

## Pasta at 10pm

> made pasta at like ten pm because why not. just butter and parmesan and way too much pepper. ate it on the couch watching old episodes. honestly perfect.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | candy | pasta at ten pm | you made pasta at ten pm because why not | 4.50s | 823 (10%) | 3, taken away | text has 4 words (max 3); needs a flavour |
| 2 | candy | ten pm why not | you made pasta at ten pm because why not, with butter and parmesan and way too much pepper, and ate it on the couch watching old episodes. honestly perfect. | 4.87s | 851 (10%) | 3, taken away | text has 4 words (max 3); needs a flavour |
| 3 | candy | ten pm butter parmesan pepper | You made pasta at ten pm because why not. | 4.70s | 827 (10%) | 3, taken away | text has 29 characters (2-20); text has 5 words (max 3); needs a flavour |

## Grandma's recipe (bittersweet)

> i made nani's dal today. first time since she passed. i had her handwriting on the card, the little notes in the margins. it didn't taste exactly like hers but it was close. i cried a bit. it was nice though, like she was in the kitchen.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | — | — | May contain sensitive content | 0.31s | — | 0 | failed |
| 2 | — | — | May contain sensitive content | 0.31s | — | 0 | failed |
| 3 | — | — | May contain sensitive content | 0.30s | — | 0 | failed |

## Exam tomorrow

> exam tomorrow. i've done what i can i think. my brain feels full. trying to just go to bed early and not open the notes again. okay. okay. it's fine.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | chrome | exam / i've done what i can | you've done what you can, but your brain feels full and you're trying to go to bed early. | 4.80s | 852 (10%) | 3, taken away | secondText has 20 characters (2-10); secondText has 5 words (max 2) |
| 2 | chrome | exam / i think | you're done what you can but your brain feels full | 4.01s | 838 (10%) | 3, taken away | ok |
| 3 | chrome | exam / it's fine | you've done what you can, your brain feels full and you're trying to rest. | 4.03s | 848 (10%) | 3, taken away | ok |

## Sunset walk

> went for a walk after dinner and the sky went completely pink. like unreal pink. everyone on the street stopped to look up. i took like forty photos and none of them got it.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | candy | the sky went completely pink | you walked after dinner and the sky went completely pink. | 3.89s | 835 (10%) | 3, taken away | text has 28 characters (2-20); text has 5 words (max 3); needs a flavour |
| 2 | chrome | sky / pink | you walked after dinner and the sky turned unreal pink, stopping everyone to look up. | 3.28s | 1036 (12%) | 2 | ok |
| 3 | candy | the sky went completely pink | you went for a walk after dinner and the sky went completely pink. like unreal pink. everyone on the street stopped to look up. i took like forty photos and none of them got it. | 4.35s | 861 (10%) | 3, taken away | text has 28 characters (2-20); text has 5 words (max 3); needs a flavour |

## Sixteen days in the new flat

> sixteen days in the new flat. today it finally smells like us? like our candles and our laundry. i unpacked the last box and put the plant on the shelf. it feels like home now.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | candy | sixteen days in the new flat. today it finally smells like us | you unpacked the last box and put the plant on the shelf. it feels like home now. | 4.10s | 852 (10%) | 3, taken away | text has 61 characters (2-20); text has 12 words (max 3); needs a flavour |
| 2 | gummy | sixteen days in the new flat. today it finally smells like us? | You unpacked the last box and put the plant on the shelf. it feels like home now. | 4.29s | 854 (10%) | 3, taken away | text has 62 characters (4-16); text has 12 words (max 3) |
| 3 | candy | sixteen days in the new flat | you unpacked the last box and put the plant on the shelf | 3.92s | 844 (10%) | 3, taken away | text has 28 characters (2-20); text has 6 words (max 3); needs a flavour |

## Rambling, lots going on

> okay so a lot happened um. work was fine, kind of boring. then i bumped into priya at the station which was random, we got a drink. oh and the plant has a new leaf. and i finally booked the dentist. anyway yeah. good day i think? yeah, a good day.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | candy | a good day | you had a good day after a lot happened | 3.99s | 852 (10%) | 3, taken away | needs a flavour |
| 2 | candy | a good day | you had a good day after a lot happened | 4.38s | 852 (10%) | 3, taken away | needs a flavour |
| 3 | candy | a good day | you had a good day after a lot happened | 4.79s | 852 (10%) | 3, taken away | needs a flavour |
