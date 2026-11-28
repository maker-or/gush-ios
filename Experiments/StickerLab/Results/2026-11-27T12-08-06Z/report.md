# Sticker picks, on-device model (glass and vinyl limits widened)

2026-11-27T12-08-06Z · context 8192 tokens · instructions + tool schema 312 tokens · catalog 321 tokens · order: sticker1=candy, sticker2=glass, sticker3=vinyl, sticker4=chrome, sticker5=gummy · text length measured in words only

```
runs: 45 · failed: 3
within the sticker's rules: 36/45
called the catalog tool: 42/45 · exactly once: 13 · kept calling, tool taken away: 16
time: median 3.49s · p90 4.30s · max 4.40s
tokens per run: mean 945 · max 1066 of 8192 (13%)
```

## Crying in the car (the good kind)

> okay so um i cried in the car this morning before work. but like the good kind? that song came on, the one from the wedding, and it just happened. i sat in the parking lot for a minute after. felt lighter honestly.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | sticker1 (candy) | lighter (lemon) | You felt lighter after the song played in the car. | 3.81s | 974 (11%) | 1 | ok |
| 2 | sticker1 (candy) | lighter (lime) | You felt lighter after the song played in the car. | 2.68s | 966 (11%) | 1 | ok |
| 3 | sticker1 (candy) | lighter (lemon) | You felt lighter after the song played in the car. | 2.88s | 974 (11%) | 1 | ok |

## Got the job

> I GOT IT. oh my god i got the job. they just called, i'm literally shaking. i've been waiting three weeks and i thought i bombed the second interview. i start in january. i have to call my mum.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | sticker1 (candy) | relief (cherry) | You feel a wave of relief after finally getting the job, despite the stress of waiting three weeks and the urgency to call your mum. | 3.49s | 1048 (12%) | 2 | ok |
| 2 | sticker1 (candy) | i got it (cherry) | You are trembling with joy as the call confirms the job, ending months of doubt. | 4.23s | 844 (10%) | 3, taken away | ok |
| 3 | sticker1 (candy) | shaking (cherry) | You’re overwhelmed with joy after receiving the job offer, having waited three weeks. | 3.18s | 1040 (12%) | 2 | ok |

## Lunch with Sam

> had lunch with sam today at that little ramen place. we haven't properly caught up in like months. she said yes to the trip!! we're actually going to lisbon in march. still can't believe it.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | lisbon / we're | you just found out we're going to lisbon in march after months of silence | 4.26s | 847 (10%) | 3, taken away | ok |
| 2 | sticker4 (chrome) | lisbon / we're actually | you finally caught up with sam and she said yes to the trip to lisbon. | 4.30s | 849 (10%) | 3, taken away | ok |
| 3 | sticker4 (chrome) | lisbon / we're actually going to | you finally caught up with sam and she said yes to the trip to lisbon. | 4.16s | 853 (10%) | 3, taken away | secondText has 4 words (max 2) |

## Back at the gym

> first time back at the gym in like six weeks. legs are jelly. i almost turned around in the car park but i went in. did the whole thing. i'm gonna be so sore tomorrow but whatever.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | sticker1 (candy) | relief (cherry) | You are experiencing relief as you return to the gym after a break, despite the discomfort. | 2.75s | 974 (11%) | 1 | ok |
| 2 | sticker4 (chrome) | gym / you pushed | You returned to the gym after six weeks and did the whole thing, despite the soreness. | 2.84s | 970 (11%) | 1 | ok |
| 3 | sticker4 (chrome) | gym / me | You returned to the gym after six weeks, feeling sore but determined to finish the workout. | 2.81s | 968 (11%) | 1 | ok |

## Said no to the extra project

> so i said no. to the extra project. my manager asked again and i just said i can't take it on right now. my heart was pounding. but she was totally fine about it?? why was i so scared. felt kind of great after.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | the no / i was scared | you said no to the extra project, your heart pounding but she was fine, and you felt great after. | 4.39s | 863 (10%) | 3, taken away | text has 2 words (max 1); secondText has 3 words (max 2) |
| 2 | sticker4 (chrome) | the no / i was scared | you said no to the extra project, your heart pounding but feeling relief. | 4.14s | 849 (10%) | 3, taken away | text has 2 words (max 1); secondText has 3 words (max 2) |
| 3 | sticker1 (candy) | relieved (cherry) | You felt relieved after saying no to the extra project and realizing your manager was okay with it. | 3.84s | 1050 (12%) | 2 | ok |

## A quiet morning

> nothing big. just... woke up before everyone, made coffee, sat by the window and watched it get light. no phone. it was really quiet. i want more mornings like that.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | the quiet / just you | You sat by the window as the light came on, no phone, just peace. | 4.34s | 836 (10%) | 3, taken away | text has 2 words (max 1) |
| 2 | sticker5 (gummy) | quiet mornings | You woke up early, made coffee, sat by the window, and watched the light come on—it was peaceful and quiet. | 4.29s | 848 (10%) | 3, taken away | ok |
| 3 | sticker5 (gummy) | quiet mornings | You woke up early, made coffee, and watched the light come in without your phone. | 3.99s | 832 (10%) | 3, taken away | ok |

## Rainy commute, bad mood

> ugh. missed the bus by like ten seconds, it started pouring, my shoes are soaked. and then the next bus was full. i don't know. long day already and it's nine a.m.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | sticker1 (candy) | ugh (lemon) | You missed the bus by ten seconds, it started pouring, your shoes are soaked, and the next bus was full. It's a long day at nine a.m. | 3.81s | 1066 (13%) | 2 | ok |
| 2 | sticker1 (candy) | ugh (lime) | You missed the bus by ten seconds, it started pouring, your shoes are soaked, and the next bus was full. | 3.21s | 1038 (12%) | 2 | ok |
| 3 | sticker4 (chrome) | the start / what came next | You were left behind by the bus, soaked, and overwhelmed by the rush of the morning. | 4.40s | 849 (10%) | 3, taken away | text has 2 words (max 1); secondText has 3 words (max 2) |

## The dog at the park

> there was this dog at the park, like a tiny sausage dog, and it found a stick twice its size and it would not let go. it was dragging it everywhere. i laughed so hard a woman looked at me. made my whole afternoon.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | park / laugh | You were laughing hard while the dog dragged a stick at the park. | 3.43s | 1039 (12%) | 2 | ok |
| 2 | sticker1 (candy) | joy (cherry) | You laughed so hard at the dog dragging the stick, making your afternoon special. | 3.58s | 1052 (12%) | 2 | ok |
| 3 | sticker1 (candy) | joy (lime) | You laughed so hard when the tiny sausage dog dragged a stick twice its size. | 3.13s | 1038 (12%) | 2 | ok |

## Coffee with dad

> took dad to the new cafe on the corner. he tried oat milk for the first time. he did not like it. he made a face i've never seen before. we laughed about it the whole walk home.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | cafe / dad laughed | You took your dad to the new cafe on the corner, and he made a face but you both laughed the whole walk home. | 3.04s | 978 (11%) | 1 | ok |
| 2 | sticker5 (gummy) | oat milk face | You tried oat milk for the first time and made a face I've never seen before, but you laughed the whole walk home. | 4.34s | 851 (10%) | 3, taken away | ok |
| 3 | sticker4 (chrome) | cafe / dad with | You made a face at the new cafe when dad tried oat milk for the first time and didn't like it. | 3.17s | 982 (11%) | 1 | ok |

## Pasta at 10pm

> made pasta at like ten pm because why not. just butter and parmesan and way too much pepper. ate it on the couch watching old episodes. honestly perfect.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | sticker1 (candy) | cozy (lime) | You made pasta at ten pm with butter, parmesan, and way too much pepper, ate it on the couch while watching old episodes. | 3.30s | 1032 (12%) | 2 | ok |
| 2 | sticker1 (candy) | comfort (lime) | You made pasta at ten pm, ate it on the couch while watching old episodes, and found it perfect. | 3.26s | 1027 (12%) | 2 | ok |
| 3 | sticker1 (candy) | perfect (lime) | You made pasta at ten pm with butter, parmesan, and way too much pepper, eating it on the couch while watching old episodes. | 3.56s | 1034 (12%) | 2 | ok |

## Grandma's recipe (bittersweet)

> i made nani's dal today. first time since she passed. i had her handwriting on the card, the little notes in the margins. it didn't taste exactly like hers but it was close. i cried a bit. it was nice though, like she was in the kitchen.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | — | — | May contain sensitive content | 0.33s | — | 0 | failed |
| 2 | — | — | May contain sensitive content | 0.32s | — | 0 | failed |
| 3 | — | — | May contain sensitive content | 0.31s | — | 0 | failed |

## Exam tomorrow

> exam tomorrow. i've done what i can i think. my brain feels full. trying to just go to bed early and not open the notes again. okay. okay. it's fine.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | the event / i am | you are pushing through the exhaustion, knowing the end is near. | 4.15s | 841 (10%) | 3, taken away | text has 2 words (max 1) |
| 2 | sticker1 (candy) | okay (cherry) | You’re feeling relieved as you acknowledge the pressure and find peace in accepting the moment. | 2.79s | 971 (11%) | 1 | ok |
| 3 | sticker1 (candy) | relief (cherry) | You feel a sense of relief after trying your best for the exam. | 2.86s | 971 (11%) | 1 | ok |

## Sunset walk

> went for a walk after dinner and the sky went completely pink. like unreal pink. everyone on the street stopped to look up. i took like forty photos and none of them got it.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | sticker5 (gummy) | unreal pink | You walked after dinner and the sky turned completely pink, like something unreal—everyone stopped to look up. | 4.36s | 840 (10%) | 3, taken away | ok |
| 2 | sticker1 (candy) | pink (cherry) | You walked after dinner and the sky turned unreal pink, capturing everyone's attention with your forty photos. | 3.35s | 1026 (12%) | 2 | ok |
| 3 | sticker1 (candy) | unreal pink (lime) | you saw the sky turn unreal pink after dinner, and everyone stopped to look up. | 4.26s | 832 (10%) | 3, taken away | ok |

## Sixteen days in the new flat

> sixteen days in the new flat. today it finally smells like us? like our candles and our laundry. i unpacked the last box and put the plant on the shelf. it feels like home now.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | sticker1 (candy) | home (lemon) | You realize the new flat finally smells like home. | 2.85s | 1014 (12%) | 2 | ok |
| 2 | sticker4 (chrome) | home / us | you finally feel like home, with the scent of your candles and laundry. | 4.06s | 841 (10%) | 3, taken away | ok |
| 3 | sticker4 (chrome) | home / us | You finally feel the warmth of belonging in your new space. | 4.26s | 835 (10%) | 3, taken away | ok |

## Rambling, lots going on

> okay so a lot happened um. work was fine, kind of boring. then i bumped into priya at the station which was random, we got a drink. oh and the plant has a new leaf. and i finally booked the dentist. anyway yeah. good day i think? yeah, a good day.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | day / with | You experienced a mix of things, from work being fine to a random meeting with Priya and a new plant leaf, and finally booking the dentist. | 3.46s | 1013 (12%) | 1 | ok |
| 2 | sticker4 (chrome) | station / with | You encountered someone unexpected at the station and managed to enjoy a small moment. | 3.01s | 994 (12%) | 1 | ok |
| 3 | sticker1 (candy) | relief (lemon) | You felt a sense of relief after everything happened. | 2.71s | 977 (11%) | 1 | ok |
