# Sticker picks, on-device model (glass and vinyl limits widened)

2026-11-27T11-40-05Z · context 8192 tokens · instructions + tool schema 316 tokens · catalog 373 tokens · order: sticker1=candy, sticker2=glass, sticker3=vinyl, sticker4=chrome, sticker5=gummy

```
runs: 45 · failed: 3
within the sticker's rules: 29/45
called the catalog tool: 42/45 · exactly once: 12 · kept calling, tool taken away: 17
time: median 3.78s · p90 4.72s · max 6.25s
tokens per run: mean 997 · max 1108 of 8192 (13%)
```

## Crying in the car (the good kind)

> okay so um i cried in the car this morning before work. but like the good kind? that song came on, the one from the wedding, and it just happened. i sat in the parking lot for a minute after. felt lighter honestly.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | sticker1 (candy) | light (lemon) | You felt lighter after the song played in the car. | 6.25s | 1030 (12%) | 1 | ok |
| 2 | sticker1 (candy) | light (lime) | You felt lighter after the song played in the car. | 3.46s | 1081 (13%) | 2 | ok |
| 3 | sticker1 (candy) | light (lime) | You felt a sense of lightness after your tears in the car. | 3.00s | 1034 (12%) | 1 | ok |

## Got the job

> I GOT IT. oh my god i got the job. they just called, i'm literally shaking. i've been waiting three weeks and i thought i bombed the second interview. i start in january. i have to call my mum.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | the event / you made it | you finally got the job after waiting three weeks and shaking with joy | 4.76s | 908 (11%) | 3, taken away | text has 9 characters (2-7); text has 2 words (max 1); secondText has 11 characters (2-10); secondText has 3 words (max 2) |
| 2 | sticker1 (candy) | shak (lime) | You're overwhelmed with joy, realizing you got the job after waiting three weeks. | 3.38s | 1096 (13%) | 2 | ok |
| 3 | sticker1 (candy) | excited (cherry) | You're overwhelmed with joy after landing the job, even though you thought you bombed the interview. | 3.61s | 1091 (13%) | 2 | ok |

## Lunch with Sam

> had lunch with sam today at that little ramen place. we haven't properly caught up in like months. she said yes to the trip!! we're actually going to lisbon in march. still can't believe it.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | lisbon / we're actually going to lisbon | you finally caught up and got excited about the trip to lisbon | 4.72s | 905 (11%) | 3, taken away | secondText has 30 characters (2-10); secondText has 5 words (max 2) |
| 2 | sticker4 (chrome) | lisbon / we're actually going to lisbon | you finally caught up and the trip is real | 4.25s | 897 (10%) | 3, taken away | secondText has 30 characters (2-10); secondText has 5 words (max 2) |
| 3 | sticker4 (chrome) | lisbon / we're actually going to lisbon in march | you finally caught up and got excited about the trip to lisbon | 4.55s | 909 (11%) | 3, taken away | secondText has 39 characters (2-10); secondText has 7 words (max 2) |

## Back at the gym

> first time back at the gym in like six weeks. legs are jelly. i almost turned around in the car park but i went in. did the whole thing. i'm gonna be so sore tomorrow but whatever.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | sticker1 (candy) | relief (cherry) | You are feeling relief after returning to the gym after six weeks. | 2.69s | 1020 (12%) | 1 | ok |
| 2 | sticker1 (candy) | relief (lime) | You're back at the gym, feeling sore but relieved. | 2.62s | 1020 (12%) | 1 | ok |
| 3 | sticker4 (chrome) | the comeback / you pushed through | you returned to the gym after six weeks, feeling weak but determined to keep going. | 4.60s | 900 (10%) | 3, taken away | text has 12 characters (2-7); text has 2 words (max 1); secondText has 18 characters (2-10); secondText has 3 words (max 2) |

## Said no to the extra project

> so i said no. to the extra project. my manager asked again and i just said i can't take it on right now. my heart was pounding. but she was totally fine about it?? why was i so scared. felt kind of great after.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | the choice / the weight | you stood firm against the extra project, feeling fear fade into quiet relief. | 5.30s | 903 (11%) | 3, taken away | text has 10 characters (2-7); text has 2 words (max 1) |
| 2 | sticker4 (chrome) | the choice / i stood firm | you faced the pressure and chose your path with quiet strength | 4.68s | 907 (11%) | 3, taken away | text has 10 characters (2-7); text has 2 words (max 1); secondText has 12 characters (2-10); secondText has 3 words (max 2) |
| 3 | sticker4 (chrome) | the choice / the weight of no | You stood firm against the extra project, your heart racing but finding relief in your decision. | 5.08s | 913 (11%) | 3, taken away | text has 10 characters (2-7); text has 2 words (max 1); secondText has 16 characters (2-10); secondText has 4 words (max 2) |

## A quiet morning

> nothing big. just... woke up before everyone, made coffee, sat by the window and watched it get light. no phone. it was really quiet. i want more mornings like that.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | sticker1 (candy) | morning (lime) | You woke up early, enjoyed quiet time, and savoured the calm of the early morning light. | 4.03s | 1033 (12%) | 1 | ok |
| 2 | sticker1 (candy) | quiet (cherry) | You woke up early, made coffee, and sat by the window watching the light come on, feeling peaceful. | 3.04s | 1023 (12%) | 1 | ok |
| 3 | sticker1 (candy) | quiet (cherry) | You woke up early, made coffee, sat by the window, and watched the light come on—everything was calm and peaceful. | 3.34s | 1031 (12%) | 1 | ok |

## Rainy commute, bad mood

> ugh. missed the bus by like ten seconds, it started pouring, my shoes are soaked. and then the next bus was full. i don't know. long day already and it's nine a.m.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | the day / ugh | You missed the bus by ten seconds, soaked your shoes, and faced a full next bus on a long morning. | 4.58s | 909 (11%) | 3, taken away | text has 2 words (max 1) |
| 2 | sticker4 (chrome) | ugh / the rush | You missed the bus by ten seconds, soaked your shoes, and faced a full next bus—your day already heavy at nine a.m. | 4.72s | 911 (11%) | 3, taken away | ok |
| 3 | sticker1 (candy) | ugh (lemon) | You missed the bus by ten seconds, it started pouring, your shoes are soaked, and the next bus was full. It's a long day at nine a.m. | 3.78s | 1108 (13%) | 2 | ok |

## The dog at the park

> there was this dog at the park, like a tiny sausage dog, and it found a stick twice its size and it would not let go. it was dragging it everywhere. i laughed so hard a woman looked at me. made my whole afternoon.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | the afternoon / laughter | you were laughing so hard at the dog dragging the stick, and it changed your whole afternoon. | 4.68s | 906 (11%) | 3, taken away | text has 13 characters (2-7); text has 2 words (max 1) |
| 2 | sticker1 (candy) | joy (cherry) | You laughed so hard as you witnessed the amusing dog at the park dragging a stick twice its size. | 3.45s | 1089 (13%) | 2 | ok |
| 3 | sticker4 (chrome) | the laugh / i laughed so hard | you laughed so hard when the dog dragged the stick, making your afternoon unforgettable. | 4.75s | 906 (11%) | 3, taken away | text has 9 characters (2-7); text has 2 words (max 1); secondText has 17 characters (2-10); secondText has 4 words (max 2) |

## Coffee with dad

> took dad to the new cafe on the corner. he tried oat milk for the first time. he did not like it. he made a face i've never seen before. we laughed about it the whole walk home.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | the walk home / we laughed | You made a face but laughed the whole way home. | 4.38s | 899 (10%) | 3, taken away | text has 13 characters (2-7); text has 3 words (max 1) |
| 2 | sticker1 (candy) | disap (lime) | You made a face you've never seen before when trying oat milk for the first time. | 3.60s | 1086 (13%) | 2 | ok |
| 3 | sticker4 (chrome) | the walk home / we laughed | You made a face but still laughed the whole way home. | 4.61s | 901 (10%) | 3, taken away | text has 13 characters (2-7); text has 3 words (max 1) |

## Pasta at 10pm

> made pasta at like ten pm because why not. just butter and parmesan and way too much pepper. ate it on the couch watching old episodes. honestly perfect.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | sticker1 (candy) | cozy (lime) | You made pasta at ten pm because why not and ate it on the couch watching old episodes, and it was honestly perfect. | 3.91s | 1098 (13%) | 2 | ok |
| 2 | sticker1 (candy) | cozy (lime) | You made pasta at ten pm with butter, parmesan, and way too much pepper while watching old episodes, and it was honestly perfect. | 3.66s | 1086 (13%) | 2 | ok |
| 3 | sticker1 (candy) | coz (lime) | You made pasta at ten pm because why not and ate it on the couch watching old episodes, honestly perfect. | 3.63s | 1087 (13%) | 2 | ok |

## Grandma's recipe (bittersweet)

> i made nani's dal today. first time since she passed. i had her handwriting on the card, the little notes in the margins. it didn't taste exactly like hers but it was close. i cried a bit. it was nice though, like she was in the kitchen.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | — | — | May contain sensitive content | 0.36s | — | 0 | failed |
| 2 | — | — | May contain sensitive content | 0.31s | — | 0 | failed |
| 3 | — | — | May contain sensitive content | 0.31s | — | 0 | failed |

## Exam tomorrow

> exam tomorrow. i've done what i can i think. my brain feels full. trying to just go to bed early and not open the notes again. okay. okay. it's fine.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | sticker1 (candy) | relief (cherry) | You feel a sense of relief after doing your best for the exam. | 2.85s | 1027 (12%) | 1 | ok |
| 2 | sticker1 (candy) | relief (cherry) | You feel a sense of relief after putting in your best effort for the exam. | 3.36s | 1082 (13%) | 2 | ok |
| 3 | sticker1 (candy) | relief (cherry) | You're feeling a sense of relief as you prepare for tomorrow’s exam. | 3.08s | 1023 (12%) | 1 | ok |

## Sunset walk

> went for a walk after dinner and the sky went completely pink. like unreal pink. everyone on the street stopped to look up. i took like forty photos and none of them got it.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | sticker1 (candy) | unreal (cherry) | You walked after dinner and the sky turned unreal pink, making everyone stop to look up. | 3.91s | 1094 (13%) | 2 | ok |
| 2 | sticker1 (candy) | unreal (cherry) | You walked after dinner and the sky turned unreal pink, catching everyone's attention as you took forty photos. | 3.66s | 1086 (13%) | 2 | ok |
| 3 | sticker1 (candy) | unreal (cherry) | You saw the sky turn unreal pink after dinner, and everyone stopped to look up. | 3.64s | 1088 (13%) | 2 | ok |

## Sixteen days in the new flat

> sixteen days in the new flat. today it finally smells like us? like our candles and our laundry. i unpacked the last box and put the plant on the shelf. it feels like home now.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | home / us | You finally feel like home after sixteen days in the new flat. | 4.05s | 893 (10%) | 3, taken away | ok |
| 2 | sticker4 (chrome) | home / us | You finally feel like home now, with the smell of candles and laundry. | 4.39s | 897 (10%) | 3, taken away | ok |
| 3 | sticker4 (chrome) | home / us | You finally feel the warmth of belonging in your new space. | 4.33s | 891 (10%) | 3, taken away | ok |

## Rambling, lots going on

> okay so a lot happened um. work was fine, kind of boring. then i bumped into priya at the station which was random, we got a drink. oh and the plant has a new leaf. and i finally booked the dentist. anyway yeah. good day i think? yeah, a good day.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | sticker1 (candy) | relief (cherry) | You experienced a lot of things, and now it feels like a relief. | 2.83s | 1043 (12%) | 1 | ok |
| 2 | sticker1 (candy) | good (lime) | You had a lot happen, but you still felt good. | 2.86s | 1038 (12%) | 1 | ok |
| 3 | sticker1 (candy) | relief (lime) | You felt a sense of relief after everything happened. | 2.71s | 1033 (12%) | 1 | ok |
