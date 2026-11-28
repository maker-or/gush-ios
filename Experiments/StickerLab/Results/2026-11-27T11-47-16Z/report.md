# Sticker picks, on-device model (glass and vinyl limits widened)

2026-11-27T11-47-16Z · context 8192 tokens · instructions + tool schema 312 tokens · catalog 321 tokens · order: sticker1=candy, sticker2=glass, sticker3=vinyl, sticker4=chrome, sticker5=gummy · text length measured in words only

```
runs: 45 · failed: 3
within the sticker's rules: 38/45
called the catalog tool: 42/45 · exactly once: 14 · kept calling, tool taken away: 9
time: median 3.15s · p90 4.15s · max 4.96s
tokens per run: mean 972 · max 1046 of 8192 (12%)
```

## Crying in the car (the good kind)

> okay so um i cried in the car this morning before work. but like the good kind? that song came on, the one from the wedding, and it just happened. i sat in the parking lot for a minute after. felt lighter honestly.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | sticker5 (gummy) | lighter | You sat in the parking lot and felt lighter after the song played. | 4.96s | 844 (10%) | 3, taken away | ok |
| 2 | sticker1 (candy) | lighter (cherry) | You felt lighter after the song played in the car. | 2.85s | 974 (11%) | 1 | ok |
| 3 | sticker1 (candy) | lighter (lime) | You felt lighter after the song played in the car. | 2.58s | 966 (11%) | 1 | ok |

## Got the job

> I GOT IT. oh my god i got the job. they just called, i'm literally shaking. i've been waiting three weeks and i thought i bombed the second interview. i start in january. i have to call my mum.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | sticker1 (candy) | shaking (cherry) | You’re overwhelmed with joy after getting the job, even though you’ve been waiting three weeks. | 3.35s | 1038 (12%) | 2 | ok |
| 2 | sticker1 (candy) | relief (cherry) | You are overwhelmed with joy after finally securing the job after waiting three weeks. | 2.91s | 972 (11%) | 1 | ok |
| 3 | sticker1 (candy) | i got it (cherry) | You are overwhelmed with joy after receiving the job offer after weeks of doubt. | 4.09s | 850 (10%) | 3, taken away | ok |

## Lunch with Sam

> had lunch with sam today at that little ramen place. we haven't properly caught up in like months. she said yes to the trip!! we're actually going to lisbon in march. still can't believe it.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | sticker1 (candy) | exc (cherry) | You couldn't believe the excitement of your Lisbon trip in March after months of not catching up. | 2.79s | 972 (11%) | 1 | ok |
| 2 | sticker4 (chrome) | lisbon / we're actually going | you finally caught up and planned a dream trip together | 4.15s | 847 (10%) | 3, taken away | secondText has 3 words (max 2) |
| 3 | sticker1 (candy) | exciting (lime) | You feel thrilled to be reconnecting with Sam after months and the excitement of the Lisbon trip in March. | 3.30s | 1035 (12%) | 2 | ok |

## Back at the gym

> first time back at the gym in like six weeks. legs are jelly. i almost turned around in the car park but i went in. did the whole thing. i'm gonna be so sore tomorrow but whatever.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | gym / you did | You came back to the gym after six weeks, despite feeling sore. | 2.80s | 973 (11%) | 1 | ok |
| 2 | sticker4 (chrome) | gym / you did | You finally returned to the gym after a long break and pushed through the challenge. | 2.81s | 967 (11%) | 1 | ok |
| 3 | sticker4 (chrome) | gym / me | You returned to the gym after a long break, feeling sore but determined. | 2.74s | 973 (11%) | 1 | ok |

## Said no to the extra project

> so i said no. to the extra project. my manager asked again and i just said i can't take it on right now. my heart was pounding. but she was totally fine about it?? why was i so scared. felt kind of great after.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | sticker1 (candy) | relief (cherry) | You felt immense relief when you finally said no to the extra project. | 2.81s | 983 (11%) | 1 | ok |
| 2 | sticker1 (candy) | relief (cherry) | You felt relieved after rejecting the extra project. | 2.80s | 1024 (12%) | 2 | ok |
| 3 | sticker1 (candy) | relief (cherry) | You felt overwhelmed by fear, but found relief after saying no to the extra project. | 3.15s | 1040 (12%) | 2 | ok |

## A quiet morning

> nothing big. just... woke up before everyone, made coffee, sat by the window and watched it get light. no phone. it was really quiet. i want more mornings like that.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | the quiet / just you | You sat by the window as the light came on, wrapped in quiet and stillness. | 4.34s | 836 (10%) | 3, taken away | text has 2 words (max 1) |
| 2 | sticker1 (candy) | quiet (cherry) | You woke up early, made coffee, and sat by the window watching the light come in, without any noise. | 3.30s | 1029 (12%) | 2 | ok |
| 3 | sticker1 (candy) | quiet (lime) | You woke up early, made coffee, and enjoyed a peaceful start to the day with no distractions. | 3.32s | 1024 (12%) | 2 | ok |

## Rainy commute, bad mood

> ugh. missed the bus by like ten seconds, it started pouring, my shoes are soaked. and then the next bus was full. i don't know. long day already and it's nine a.m.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | missed / the bus | You missed the bus by ten seconds, it started pouring, your shoes are soaked, and the next bus was full. | 3.27s | 1046 (12%) | 2 | ok |
| 2 | sticker1 (candy) | ugh (cherry) | You missed the bus by ten seconds and it started pouring, your shoes are soaked, and the next bus was full. | 3.31s | 1038 (12%) | 2 | ok |
| 3 | sticker4 (chrome) | the rush / i don't know | you were left behind by time and rain, carrying the weight of a long start. | 4.34s | 849 (10%) | 3, taken away | text has 2 words (max 1); secondText has 3 words (max 2) |

## The dog at the park

> there was this dog at the park, like a tiny sausage dog, and it found a stick twice its size and it would not let go. it was dragging it everywhere. i laughed so hard a woman looked at me. made my whole afternoon.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | sticker1 (candy) | joy (cherry) | You laughed so hard when the dog dragged the stick, making your afternoon special. | 3.46s | 1037 (12%) | 2 | ok |
| 2 | sticker1 (candy) | joy (cherry) | You felt a burst of joy when you laughed so hard at the dog's playful struggle. | 3.12s | 1034 (12%) | 2 | ok |
| 3 | sticker4 (chrome) | play / fun fight | You were laughing hard as you saw the dog's playful struggle with the stick. | 3.52s | 1037 (12%) | 2 | ok |

## Coffee with dad

> took dad to the new cafe on the corner. he tried oat milk for the first time. he did not like it. he made a face i've never seen before. we laughed about it the whole walk home.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | cafe / dad laughed | You made a face you've never seen before and laughed with dad about oat milk. | 2.95s | 972 (11%) | 1 | ok |
| 2 | sticker5 (gummy) | oat milk face | you made a face when trying oat milk, but we laughed the whole walk home | 4.19s | 839 (10%) | 3, taken away | ok |
| 3 | sticker4 (chrome) | walk / we laughed | You made a face at the cafe, then laughed the whole walk home. | 3.24s | 1035 (12%) | 2 | ok |

## Pasta at 10pm

> made pasta at like ten pm because why not. just butter and parmesan and way too much pepper. ate it on the couch watching old episodes. honestly perfect.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | sticker1 (candy) | perfect (lime) | You made pasta at ten pm with butter, parmesan, and way too much pepper, eating it on the couch while watching old episodes. | 3.38s | 1030 (12%) | 2 | ok |
| 2 | sticker1 (candy) | perfect (lime) | You made pasta at ten pm with butter, parmesan, and way too much pepper, and ate it on the couch watching old episodes, feeling comfort. | 3.35s | 1033 (12%) | 2 | ok |
| 3 | sticker1 (candy) | perfect (lime) | You made pasta at ten pm, buttered it with parmesan, and added way too much pepper, enjoying it on the couch while watching old episodes. | 3.55s | 1026 (12%) | 2 | ok |

## Grandma's recipe (bittersweet)

> i made nani's dal today. first time since she passed. i had her handwriting on the card, the little notes in the margins. it didn't taste exactly like hers but it was close. i cried a bit. it was nice though, like she was in the kitchen.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | — | — | May contain sensitive content | 0.33s | — | 0 | failed |
| 2 | — | — | May contain sensitive content | 0.30s | — | 0 | failed |
| 3 | — | — | May contain sensitive content | 0.31s | — | 0 | failed |

## Exam tomorrow

> exam tomorrow. i've done what i can i think. my brain feels full. trying to just go to bed early and not open the notes again. okay. okay. it's fine.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | exam / it's fine | You feel overwhelmed by the upcoming exam and are trying to calm down by going to bed early. | 2.88s | 975 (11%) | 1 | ok |
| 2 | sticker4 (chrome) | exam / it's fine | you're relieved that you’ve done what you can for the exam and it’s okay to rest. | 2.92s | 981 (11%) | 1 | ok |
| 3 | sticker1 (candy) | okay (cherry) | You've found peace after a stressful day. | 3.03s | 1015 (12%) | 2 | ok |

## Sunset walk

> went for a walk after dinner and the sky went completely pink. like unreal pink. everyone on the street stopped to look up. i took like forty photos and none of them got it.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | sticker1 (candy) | unreal pink | You walked after dinner and the sky turned unreal pink, drawing everyone’s attention. | 4.44s | 832 (10%) | 3, taken away | needs a flavour |
| 2 | sticker1 (candy) | pink (cherry) | You walked after dinner and the sky turned unreal pink, stopping everyone to look up. | 3.08s | 1029 (12%) | 2 | ok |
| 3 | sticker1 (candy) | pink (cherry) | You walked after dinner and the sky turned unreal pink, drawing everyone's attention. | 3.14s | 1029 (12%) | 2 | ok |

## Sixteen days in the new flat

> sixteen days in the new flat. today it finally smells like us? like our candles and our laundry. i unpacked the last box and put the plant on the shelf. it feels like home now.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | home / us | You finally feel like home, with the smell of your candles and laundry. | 3.88s | 841 (10%) | 3, taken away | ok |
| 2 | sticker1 (candy) | home (cherry) | You feel home after unpacking and setting up the new flat. | 2.87s | 1018 (12%) | 2 | ok |
| 3 | sticker4 (chrome) | home / us | you finally feel like home after sixteen days in the new flat. | 3.75s | 837 (10%) | 3, taken away | ok |

## Rambling, lots going on

> okay so a lot happened um. work was fine, kind of boring. then i bumped into priya at the station which was random, we got a drink. oh and the plant has a new leaf. and i finally booked the dentist. anyway yeah. good day i think? yeah, a good day.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | sticker2 (glass) | good | You experienced a mix of work boredom, a random encounter, a drink, a plant update, and a dentist booking. | 3.02s | 996 (12%) | 1 | ok |
| 2 | sticker4 (chrome) | station / with | You encountered someone unexpected at the station, making the day a bit chaotic but also full of small joys. | 2.97s | 994 (12%) | 1 | ok |
| 3 | sticker4 (chrome) | station / random encounter | You stumbled upon a random meeting at the station. | 2.61s | 984 (12%) | 1 | ok |
