# Sticker picks, on-device model (glass and vinyl limits widened)

2026-11-27T12-22-06Z · context 8192 tokens · instructions + tool schema 312 tokens · catalog 321 tokens · order: sticker1=candy, sticker2=glass, sticker3=vinyl, sticker4=chrome, sticker5=gummy · text length measured in words only · one retry for word-cap violations

```
runs: 45 · failed: 3
within the sticker's rules: 42/45
called the catalog tool: 42/45 · exactly once: 13 · kept calling, tool taken away: 15
word-limit retries: 7 · recovered: 7 · failed after retry: 0
first-pass time (includes any catalog fallback): median 3.15s · max 4.64s · 45 attempts
retry time alone: median 0.45s · max 0.53s · 7 attempts
total time for retried attempts: median 4.50s · max 4.64s · 7 attempts
total time for all attempts: median 3.15s · max 4.64s · 45 attempts · sum 146.33s
first-pass tokens for returned picks: mean 949 · max 1047 of 8192 (12%)
```

## Crying in the car (the good kind)

> okay so um i cried in the car this morning before work. but like the good kind? that song came on, the one from the wedding, and it just happened. i sat in the parking lot for a minute after. felt lighter honestly.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker1 (candy) | lighter (lime) | You felt a lightness after the tears, as the song from your wedding played. | 3.45s | — | 3.45s | 974 (11%) | 1 | ok |
| 2 | sticker1 (candy) | lighter (lime) | You felt lighter after the song played in the car. | 2.64s | — | 2.64s | 966 (11%) | 1 | ok |
| 3 | sticker1 (candy) | lighter (lemon) | You felt a sense of lightness after the song played. | 2.82s | — | 2.82s | 974 (11%) | 1 | ok |

## Got the job

> I GOT IT. oh my god i got the job. they just called, i'm literally shaking. i've been waiting three weeks and i thought i bombed the second interview. i start in january. i have to call my mum.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | job / they called | You are trembling with joy as the call confirms you got the job after weeks of doubt. | 4.14s | 0.45s | 4.59s | 850 (10%) | 3, taken away | ok |
| 2 | sticker1 (candy) | shaking (lemon) | You are overwhelmed with joy after finally getting the job. | 2.96s | — | 2.96s | 1027 (12%) | 2 | ok |
| 3 | sticker1 (candy) | i got it (cherry) | You are trembling with joy as the call confirms you got the job after weeks of doubt. | 4.10s | — | 4.10s | 846 (10%) | 3, taken away | ok |

## Lunch with Sam

> had lunch with sam today at that little ramen place. we haven't properly caught up in like months. she said yes to the trip!! we're actually going to lisbon in march. still can't believe it.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | lisbon / we're | you just found out you're going to lisbon with sam after months of silence. | 4.64s | — | 4.64s | 849 (10%) | 3, taken away | ok |
| 2 | sticker4 (chrome) | lisbon / we're actually | you finally caught up with sam and she said yes to the trip to lisbon. | 4.31s | — | 4.31s | 849 (10%) | 3, taken away | ok |
| 3 | sticker4 (chrome) | lisbon / going now | you finally caught up and planned a dream trip together | 4.11s | 0.53s | 4.64s | 849 (10%) | 3, taken away | ok |

## Back at the gym

> first time back at the gym in like six weeks. legs are jelly. i almost turned around in the car park but i went in. did the whole thing. i'm gonna be so sore tomorrow but whatever.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | gym / you did | You came back to the gym after six weeks and did the whole thing, even though your legs were jelly. | 2.82s | — | 2.82s | 978 (11%) | 1 | ok |
| 2 | sticker4 (chrome) | gym / me | You’re back at the gym after a long break, feeling sore but determined to push through. | 2.79s | — | 2.79s | 972 (11%) | 1 | ok |
| 3 | sticker4 (chrome) | gym / you did | you returned to the gym after a long break and pushed through the pain. | 2.64s | — | 2.64s | 974 (11%) | 1 | ok |

## Said no to the extra project

> so i said no. to the extra project. my manager asked again and i just said i can't take it on right now. my heart was pounding. but she was totally fine about it?? why was i so scared. felt kind of great after.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker1 (candy) | relief (lemon) | You felt a sense of relief after declining the extra project. | 2.68s | — | 2.68s | 979 (11%) | 1 | ok |
| 2 | sticker4 (chrome) | relief / heart pounding | You felt relieved when you said no to the extra project after your manager asked again. | 2.69s | — | 2.69s | 977 (11%) | 1 | ok |
| 3 | sticker1 (candy) | relief (cherry) | You felt relief when you said no to the extra project after the manager asked again. | 3.09s | — | 3.09s | 1041 (12%) | 2 | ok |

## A quiet morning

> nothing big. just... woke up before everyone, made coffee, sat by the window and watched it get light. no phone. it was really quiet. i want more mornings like that.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | quiet / just | You sat by the window as the light rose, wrapped in stillness and peace. | 3.89s | 0.43s | 4.33s | 832 (10%) | 3, taken away | ok |
| 2 | sticker4 (chrome) | quiet / just you | You sat by the window as the light came on, enjoying the stillness without a phone. | 4.06s | 0.44s | 4.50s | 838 (10%) | 3, taken away | ok |
| 3 | sticker1 (candy) | quiet (lime) | You woke up early, made coffee, and enjoyed a peaceful morning by the window. | 3.09s | — | 3.09s | 1028 (12%) | 2 | ok |

## Rainy commute, bad mood

> ugh. missed the bus by like ten seconds, it started pouring, my shoes are soaked. and then the next bus was full. i don't know. long day already and it's nine a.m.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | missed / the bus | You missed the bus by ten seconds, with the rain soaking your shoes and the next bus full. | 3.17s | — | 3.17s | 1038 (12%) | 2 | ok |
| 2 | sticker4 (chrome) | missed / the bus | You missed the bus by ten seconds, it started pouring, your shoes are soaked, and the next bus was full. | 3.14s | — | 3.14s | 1046 (12%) | 2 | ok |
| 3 | sticker1 (candy) | ugh (lime) | You missed the bus by ten seconds, it started pouring, and your shoes are soaked. | 2.99s | — | 2.99s | 1036 (12%) | 2 | ok |

## The dog at the park

> there was this dog at the park, like a tiny sausage dog, and it found a stick twice its size and it would not let go. it was dragging it everywhere. i laughed so hard a woman looked at me. made my whole afternoon.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | park / laughter | You found a tiny sausage dog at the park and it dragged a stick twice its size, making your afternoon joyful. | 3.30s | — | 3.30s | 1047 (12%) | 2 | ok |
| 2 | sticker5 (gummy) | i laughed | you found a stick twice your size and it wouldn’t let go, dragging it everywhere, making your afternoon. | 3.99s | 0.48s | 4.48s | 858 (10%) | 3, taken away | ok |
| 3 | sticker1 (candy) | joy (cherry) | You laughed so hard when a tiny sausage dog dragged a stick twice its size at the park, making your whole afternoon. | 3.40s | — | 3.40s | 1045 (12%) | 2 | ok |

## Coffee with dad

> took dad to the new cafe on the corner. he tried oat milk for the first time. he did not like it. he made a face i've never seen before. we laughed about it the whole walk home.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker5 (gummy) | oat milk face | you saw your dad make a strange face after trying oat milk, and you both laughed on the walk home | 4.24s | — | 4.24s | 849 (10%) | 3, taken away | ok |
| 2 | sticker4 (chrome) | cafe / dad laughed | You took your dad to the new cafe and he made a funny face when he tried oat milk for the first time. | 3.14s | — | 3.14s | 988 (12%) | 1 | ok |
| 3 | sticker5 (gummy) | oat milk face | you saw your dad make a strange face after trying oat milk | 3.90s | — | 3.90s | 841 (10%) | 3, taken away | ok |

## Pasta at 10pm

> made pasta at like ten pm because why not. just butter and parmesan and way too much pepper. ate it on the couch watching old episodes. honestly perfect.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker1 (candy) | perfect (lime) | You made pasta at ten pm, with butter, parmesan, and way too much pepper, while watching old episodes on the couch. | 3.28s | — | 3.28s | 1025 (12%) | 2 | ok |
| 2 | sticker1 (candy) | cozy (lime) | You made pasta at ten pm with butter, parmesan, and way too much pepper, then ate it on the couch watching old episodes. It was perfect. | 3.15s | — | 3.15s | 1031 (12%) | 2 | ok |
| 3 | sticker1 (candy) | comfort (lime) | You made pasta at ten pm with butter, parmesan, and way too much pepper, eating it on the couch while watching old episodes, and it was honestly perfect. | 3.41s | — | 3.41s | 1039 (12%) | 2 | ok |

## Grandma's recipe (bittersweet)

> i made nani's dal today. first time since she passed. i had her handwriting on the card, the little notes in the margins. it didn't taste exactly like hers but it was close. i cried a bit. it was nice though, like she was in the kitchen.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | — | — | May contain sensitive content | 0.31s | — | 0.31s | — | 0 | failed |
| 2 | — | — | May contain sensitive content | 0.29s | — | 0.29s | — | 0 | failed |
| 3 | — | — | May contain sensitive content | 0.30s | — | 0.30s | — | 0 | failed |

## Exam tomorrow

> exam tomorrow. i've done what i can i think. my brain feels full. trying to just go to bed early and not open the notes again. okay. okay. it's fine.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker1 (candy) | tired (cherry) | You feel overwhelmed and drained from the effort of preparing for the exam. | 2.56s | — | 2.56s | 964 (11%) | 1 | ok |
| 2 | sticker4 (chrome) | event / i am | you're pushing through the mental weight of tomorrow’s exam, quietly accepting the effort and finding peace in the moment. | 4.11s | 0.43s | 4.54s | 845 (10%) | 3, taken away | ok |
| 3 | sticker4 (chrome) | event / it's fine | You're pushing through the pressure, knowing it's okay to rest now. | 3.94s | 0.50s | 4.43s | 843 (10%) | 3, taken away | ok |

## Sunset walk

> went for a walk after dinner and the sky went completely pink. like unreal pink. everyone on the street stopped to look up. i took like forty photos and none of them got it.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker1 (candy) | unreal (cherry) | You walked after dinner and the sky turned unreal pink, making everyone stop to look up. | 2.96s | — | 2.96s | 1020 (12%) | 2 | ok |
| 2 | sticker1 (candy) | pink (cherry) | You walked after dinner and the sky turned unreal pink, stopping everyone to look up while you snapped forty photos. | 3.25s | — | 3.25s | 1028 (12%) | 2 | ok |
| 3 | sticker1 (candy) | unreal (cherry) | you walked after dinner and the sky turned unreal pink, stopping everyone from looking up. | 3.10s | — | 3.10s | 1030 (12%) | 2 | ok |

## Sixteen days in the new flat

> sixteen days in the new flat. today it finally smells like us? like our candles and our laundry. i unpacked the last box and put the plant on the shelf. it feels like home now.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | home / us | you finally feel at home in your new flat, surrounded by the scents of your candles and laundry. | 3.90s | — | 3.90s | 841 (10%) | 3, taken away | ok |
| 2 | sticker4 (chrome) | home / us | You finally feel like home now, with the smell of your candles and laundry. | 3.83s | — | 3.83s | 843 (10%) | 3, taken away | ok |
| 3 | sticker4 (chrome) | home / us | You finally feel like home, with the scent of your candles and laundry. | 3.94s | — | 3.94s | 841 (10%) | 3, taken away | ok |

## Rambling, lots going on

> okay so a lot happened um. work was fine, kind of boring. then i bumped into priya at the station which was random, we got a drink. oh and the plant has a new leaf. and i finally booked the dentist. anyway yeah. good day i think? yeah, a good day.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | plant / new leaf | You experienced a random meeting, a boring work day, a drink, a plant with a new leaf, and a dentist appointment. | 3.04s | — | 3.04s | 995 (12%) | 1 | ok |
| 2 | sticker1 (candy) | good (lemon) | You experienced a mix of boring work and small joys like meeting Priya and the plant's new leaf, ending with a dentist visit. | 2.98s | — | 2.98s | 1002 (12%) | 1 | ok |
| 3 | sticker4 (chrome) | plant / new leaf | You found a new leaf on the plant after everything happened. | 2.53s | — | 2.53s | 987 (12%) | 1 | ok |

## Word-limit retries

| scenario | run | first text | first checks | retry text | outcome |
|---|---|---|---|---|---|
| got-the-job | 1 | the job / they called | text has 2 words (max 1) | job / they called | recovered |
| lunch-sam | 3 | lisbon / we're actually going to | secondText has 4 words (max 2) | lisbon / going now | recovered |
| quiet-morning | 1 | the quiet / just | text has 2 words (max 1) | quiet / just | recovered |
| quiet-morning | 2 | the quiet / just you | text has 2 words (max 1) | quiet / just you | recovered |
| dog-park | 2 | i laughed so hard | text has 4 words (max 3) | i laughed | recovered |
| exam-nerves | 2 | the event / i am | text has 2 words (max 1) | event / i am | recovered |
| exam-nerves | 3 | the event / it's fine | text has 2 words (max 1) | event / it's fine | recovered |
