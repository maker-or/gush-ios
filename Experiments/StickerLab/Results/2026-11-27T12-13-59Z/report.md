# Sticker picks, on-device model (glass and vinyl limits widened)

2026-11-27T12-13-59Z · context 8192 tokens · instructions + tool schema 312 tokens · catalog 321 tokens · order: sticker1=candy, sticker2=glass, sticker3=vinyl, sticker4=chrome, sticker5=gummy · text length measured in words only · one retry for word-cap violations

```
runs: 45 · failed: 3
within the sticker's rules: 42/45
called the catalog tool: 42/45 · exactly once: 16 · kept calling, tool taken away: 13
word-limit retries: 3 · recovered: 3 · failed after retry: 0
first-pass time (includes any catalog fallback): median 3.24s · max 4.43s · 45 attempts
retry time alone: median 0.54s · max 0.59s · 3 attempts
total time for retried attempts: median 4.67s · max 4.68s · 3 attempts
total time for all attempts: median 3.24s · max 4.68s · 45 attempts · sum 145.81s
first-pass tokens for returned picks: mean 953 · max 1046 of 8192 (12%)
```

## Crying in the car (the good kind)

> okay so um i cried in the car this morning before work. but like the good kind? that song came on, the one from the wedding, and it just happened. i sat in the parking lot for a minute after. felt lighter honestly.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker1 (candy) | light (lime) | You felt a sense of relief after the song played in the car. | 3.63s | — | 3.63s | 972 (11%) | 1 | ok |
| 2 | sticker1 (candy) | light (lemon) | You felt a gentle lift after the tears, as if the song carried you forward. | 3.00s | — | 3.00s | 978 (11%) | 1 | ok |
| 3 | sticker1 (candy) | lighter (lime) | you felt lighter after the song played in the car. | 2.59s | — | 2.59s | 966 (11%) | 1 | ok |

## Got the job

> I GOT IT. oh my god i got the job. they just called, i'm literally shaking. i've been waiting three weeks and i thought i bombed the second interview. i start in january. i have to call my mum.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker1 (candy) | relief (cherry) | You are overwhelmed with joy as you finally got the job after waiting three weeks. | 2.85s | — | 2.85s | 974 (11%) | 1 | ok |
| 2 | sticker4 (chrome) | job / they | You’re overwhelmed with joy after getting the job, barely able to breathe. | 2.79s | — | 2.79s | 981 (11%) | 1 | ok |
| 3 | sticker1 (candy) | shaking (lemon) | You're overwhelmed with joy after receiving the news of your new job. | 3.16s | — | 3.16s | 1036 (12%) | 2 | ok |

## Lunch with Sam

> had lunch with sam today at that little ramen place. we haven't properly caught up in like months. she said yes to the trip!! we're actually going to lisbon in march. still can't believe it.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker1 (candy) | excitement (lime) | You felt thrilled about the upcoming trip to Lisbon. | 3.14s | — | 3.14s | 1023 (12%) | 2 | ok |
| 2 | sticker1 (candy) | exc (cherry) | You felt an overwhelming joy about the upcoming trip to Lisbon. | 3.10s | — | 3.10s | 980 (11%) | 1 | ok |
| 3 | sticker4 (chrome) | lisbon / we're | you finally caught up with sam and she said yes to the trip to lisbon in march. | 4.20s | — | 4.20s | 851 (10%) | 3, taken away | ok |

## Back at the gym

> first time back at the gym in like six weeks. legs are jelly. i almost turned around in the car park but i went in. did the whole thing. i'm gonna be so sore tomorrow but whatever.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | gym / you did | You returned to the gym after six weeks and pushed through the soreness. | 2.72s | — | 2.72s | 972 (11%) | 1 | ok |
| 2 | sticker4 (chrome) | gym / you did | You are back at the gym after six weeks and did the whole thing despite your sore legs. | 2.89s | — | 2.89s | 973 (11%) | 1 | ok |
| 3 | sticker1 (candy) | relief (cherry) | You’re feeling a wave of relief as you return to the gym after a long break. | 2.69s | — | 2.69s | 966 (11%) | 1 | ok |

## Said no to the extra project

> so i said no. to the extra project. my manager asked again and i just said i can't take it on right now. my heart was pounding. but she was totally fine about it?? why was i so scared. felt kind of great after.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker1 (candy) | relief (cherry) | You felt a sense of relief after saying no to the extra project and being reassured. | 3.07s | — | 3.07s | 985 (12%) | 1 | ok |
| 2 | sticker4 (chrome) | no / because | You said no to the extra project, feeling scared but then feeling great. | 4.14s | 0.54s | 4.68s | 853 (10%) | 3, taken away | ok |
| 3 | sticker1 (candy) | relief (lemon) | You felt relief after saying no to the extra project and the pressure lifted. | 2.77s | — | 2.77s | 975 (11%) | 1 | ok |

## A quiet morning

> nothing big. just... woke up before everyone, made coffee, sat by the window and watched it get light. no phone. it was really quiet. i want more mornings like that.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | quiet / just you | You woke up early, made coffee, sat by the window, and watched the light come on in the stillness. | 4.21s | 0.46s | 4.67s | 848 (10%) | 3, taken away | ok |
| 2 | sticker1 (candy) | quiet (cherry) | You woke up early and enjoyed the quiet, watching the light come in without distractions. | 3.48s | — | 3.48s | 1031 (12%) | 2 | ok |
| 3 | sticker5 (gummy) | morning quiet | You woke up early, made coffee, sat by the window, and watched the light come on in complete silence. | 4.26s | — | 4.26s | 842 (10%) | 3, taken away | ok |

## Rainy commute, bad mood

> ugh. missed the bus by like ten seconds, it started pouring, my shoes are soaked. and then the next bus was full. i don't know. long day already and it's nine a.m.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | missed / the bus | You missed the bus by ten seconds, it started pouring, your shoes are soaked, and the next bus was full. | 3.26s | — | 3.26s | 1046 (12%) | 2 | ok |
| 2 | sticker1 (candy) | ugh (cherry) | You missed the bus by ten seconds and it started pouring. | 3.04s | — | 3.04s | 1024 (12%) | 2 | ok |
| 3 | sticker4 (chrome) | bus / was missed | You missed the bus by ten seconds, and it started pouring. | 3.31s | — | 3.31s | 1046 (12%) | 2 | ok |

## The dog at the park

> there was this dog at the park, like a tiny sausage dog, and it found a stick twice its size and it would not let go. it was dragging it everywhere. i laughed so hard a woman looked at me. made my whole afternoon.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker1 (candy) | laugh (cherry) | You laughed so hard watching the dog drag a stick twice its size. | 3.27s | — | 3.27s | 1032 (12%) | 2 | ok |
| 2 | sticker5 (gummy) | laugh so hard | You laughed so hard when the dog dragged the stick, making your afternoon unforgettable. | 4.06s | — | 4.06s | 852 (10%) | 3, taken away | ok |
| 3 | sticker1 (candy) | laughter (lime) | You experienced a moment of laughter as the dog dragged the stick, making your afternoon unforgettable. | 3.26s | — | 3.26s | 1043 (12%) | 2 | ok |

## Coffee with dad

> took dad to the new cafe on the corner. he tried oat milk for the first time. he did not like it. he made a face i've never seen before. we laughed about it the whole walk home.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | walk / laughed together | you made a face but we laughed the whole way home | 4.07s | 0.59s | 4.66s | 847 (10%) | 3, taken away | ok |
| 2 | sticker5 (gummy) | oat milk face | You tried oat milk for the first time and made a face I've never seen before, but you laughed the whole walk home. | 4.42s | — | 4.42s | 851 (10%) | 3, taken away | ok |
| 3 | sticker4 (chrome) | walk / we laughed | You took dad to the new cafe on the corner and made a funny face when he tried oat milk for the first time. | 3.24s | — | 3.24s | 990 (12%) | 1 | ok |

## Pasta at 10pm

> made pasta at like ten pm because why not. just butter and parmesan and way too much pepper. ate it on the couch watching old episodes. honestly perfect.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker1 (candy) | perfect (lime) | You made pasta at ten pm with butter, parmesan, and way too much pepper, then ate it on the couch while watching old episodes. | 3.46s | — | 3.46s | 1032 (12%) | 2 | ok |
| 2 | sticker1 (candy) | perfect (lime) | you made pasta at ten pm with butter, parmesan, and way too much pepper, enjoying it on the couch while watching old episodes. | 3.29s | — | 3.29s | 1030 (12%) | 2 | ok |
| 3 | sticker5 (gummy) | perfect pasta | You made pasta late, ate it on the couch, and found it perfect. | 4.02s | — | 4.02s | 832 (10%) | 3, taken away | ok |

## Grandma's recipe (bittersweet)

> i made nani's dal today. first time since she passed. i had her handwriting on the card, the little notes in the margins. it didn't taste exactly like hers but it was close. i cried a bit. it was nice though, like she was in the kitchen.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | — | — | May contain sensitive content | 0.32s | — | 0.32s | — | 0 | failed |
| 2 | — | — | May contain sensitive content | 0.30s | — | 0.30s | — | 0 | failed |
| 3 | — | — | May contain sensitive content | 0.32s | — | 0.32s | — | 0 | failed |

## Exam tomorrow

> exam tomorrow. i've done what i can i think. my brain feels full. trying to just go to bed early and not open the notes again. okay. okay. it's fine.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | exam / it's fine | You're feeling relieved as you acknowledge the pressure of the exam and decide to rest. | 2.91s | — | 2.91s | 971 (11%) | 1 | ok |
| 2 | sticker1 (candy) | okay (cherry) | You feel a sense of relief after putting in your best effort. | 3.19s | — | 3.19s | 1020 (12%) | 2 | ok |
| 3 | sticker1 (candy) | okay (lemon) | You feel a sense of relief after managing the stress of your exam preparation. | 2.99s | — | 2.99s | 1024 (12%) | 2 | ok |

## Sunset walk

> went for a walk after dinner and the sky went completely pink. like unreal pink. everyone on the street stopped to look up. i took like forty photos and none of them got it.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker5 (gummy) | unreal pink | You walked after dinner and saw the sky turn completely pink, and everyone stopped to look up. | 4.43s | — | 4.43s | 836 (10%) | 3, taken away | ok |
| 2 | sticker1 (candy) | unreal pink (lime) | You walked after dinner and the sky turned unreal pink, drawing everyone’s gaze. | 4.07s | — | 4.07s | 832 (10%) | 3, taken away | ok |
| 3 | sticker1 (candy) | pink (cherry) | You walked after dinner and the sky turned unreal pink, making everyone stop to look up. | 3.63s | — | 3.63s | 1036 (12%) | 2 | ok |

## Sixteen days in the new flat

> sixteen days in the new flat. today it finally smells like us? like our candles and our laundry. i unpacked the last box and put the plant on the shelf. it feels like home now.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | home / us | You finally feel the warmth of home as the scent of candles and laundry fills the new flat. | 4.26s | — | 4.26s | 839 (10%) | 3, taken away | ok |
| 2 | sticker4 (chrome) | home / us | you finally feel at home in the new flat, surrounded by your things and the scent of your candles. | 4.09s | — | 4.09s | 843 (10%) | 3, taken away | ok |
| 3 | sticker4 (chrome) | home / us | You finally feel like home, with the scent of your candles and laundry filling the new flat. | 4.17s | — | 4.17s | 839 (10%) | 3, taken away | ok |

## Rambling, lots going on

> okay so a lot happened um. work was fine, kind of boring. then i bumped into priya at the station which was random, we got a drink. oh and the plant has a new leaf. and i finally booked the dentist. anyway yeah. good day i think? yeah, a good day.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | station / with | You bumped into Priya at the station, which was random. | 2.76s | — | 2.76s | 999 (12%) | 1 | ok |
| 2 | sticker1 (candy) | good (cherry) | You experienced a good day with unexpected moments and small joys. | 2.70s | — | 2.70s | 990 (12%) | 1 | ok |
| 3 | sticker4 (chrome) | station / with | You bumped into Priya at the station, a random moment. | 2.68s | — | 2.68s | 985 (12%) | 1 | ok |

## Word-limit retries

| scenario | run | first text | first checks | retry text | outcome |
|---|---|---|---|---|---|
| said-no | 2 | the no / why was i so scared | text has 2 words (max 1); secondText has 5 words (max 2) | no / because | recovered |
| quiet-morning | 1 | the quiet / just you | text has 2 words (max 1) | quiet / just you | recovered |
| dad-cafe | 1 | the walk home / we laughed about it | text has 3 words (max 1); secondText has 4 words (max 2) | walk / laughed together | recovered |
