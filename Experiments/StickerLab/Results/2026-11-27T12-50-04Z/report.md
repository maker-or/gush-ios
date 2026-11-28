# Sticker picks, on-device model (glass and vinyl limits widened)

2026-11-27T12-50-04Z · context 8192 tokens · instructions + tool schema 312 tokens · catalog 235 tokens · order: sticker2=glass, sticker3=vinyl, sticker5=gummy · text length measured in words only · one retry for word-cap violations · candy and chrome hidden · feel guidance enabled

```
runs: 45 · failed: 3
within the sticker's rules: 42/45
called the catalog tool: 42/45 · exactly once: 42 · kept calling, tool taken away: 0
word-limit retries: 0 · recovered: 0 · failed after retry: 0
first-pass time (includes any catalog fallback): median 4.63s · max 9.78s · 45 attempts
retry time alone: — (0 attempts)
total time for retried attempts: — (0 attempts)
total time for all attempts: median 4.63s · max 9.78s · 45 attempts · sum 206.92s
first-pass tokens for returned picks: mean 837 · max 862 of 8192 (10%)
```

## Crying in the car (the good kind)

> okay so um i cried in the car this morning before work. but like the good kind? that song came on, the one from the wedding, and it just happened. i sat in the parking lot for a minute after. felt lighter honestly.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker2 (glass) | at peace | you felt at peace after the song came on and the moment passed. | 7.94s | — | 7.94s | 840 (10%) | 1 | ok |
| 2 | sticker2 (glass) | light | you felt lighter after the song played in the car. | 4.75s | — | 4.75s | 832 (10%) | 1 | ok |
| 3 | sticker2 (glass) | at peace | You felt at peace after the song played. | 4.71s | — | 4.71s | 830 (10%) | 1 | ok |

## Got the job

> I GOT IT. oh my god i got the job. they just called, i'm literally shaking. i've been waiting three weeks and i thought i bombed the second interview. i start in january. i have to call my mum.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker3 (vinyl) | I WON | You are overwhelmed with joy and relief after getting the job. | 4.82s | — | 4.82s | 837 (10%) | 1 | ok |
| 2 | sticker2 (glass) | at peace | You're overwhelmed with joy after finally getting the job, despite the stress of waiting. | 5.18s | — | 5.18s | 838 (10%) | 1 | ok |
| 3 | sticker3 (vinyl) | I WON | You are overwhelmed with joy and relief after receiving the job offer after waiting three weeks. | 4.77s | — | 4.77s | 847 (10%) | 1 | ok |

## Lunch with Sam

> had lunch with sam today at that little ramen place. we haven't properly caught up in like months. she said yes to the trip!! we're actually going to lisbon in march. still can't believe it.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker3 (vinyl) | EXCITED | You felt thrilled about the upcoming trip to Lisbon. | 4.63s | — | 4.63s | 832 (10%) | 1 | ok |
| 2 | sticker3 (vinyl) | EXCITED | You were filled with joy and anticipation when you realized you were going to Lisbon in March. | 4.54s | — | 4.54s | 838 (10%) | 1 | ok |
| 3 | sticker3 (vinyl) | EXCITED | You are thrilled to finally reconnect with Sam and start the exciting journey to Lisbon in March. | 4.54s | — | 4.54s | 838 (10%) | 1 | ok |

## Back at the gym

> first time back at the gym in like six weeks. legs are jelly. i almost turned around in the car park but i went in. did the whole thing. i'm gonna be so sore tomorrow but whatever.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker2 (glass) | at peace | You made it back to the gym after a long break and felt calm about pushing through the workout. | 4.89s | — | 4.89s | 837 (10%) | 1 | ok |
| 2 | sticker2 (glass) | relief | You felt relieved as you returned to the gym after six weeks, even though your legs were sore. | 4.21s | — | 4.21s | 834 (10%) | 1 | ok |
| 3 | sticker2 (glass) | at peace | You felt relief as you returned to the gym and overcame the discomfort of your sore legs. | 4.16s | — | 4.16s | 832 (10%) | 1 | ok |

## Said no to the extra project

> so i said no. to the extra project. my manager asked again and i just said i can't take it on right now. my heart was pounding. but she was totally fine about it?? why was i so scared. felt kind of great after.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker2 (glass) | at peace | You felt at peace after saying no to the extra project. | 4.27s | — | 4.27s | 839 (10%) | 1 | ok |
| 2 | sticker2 (glass) | at peace | You felt at peace after deciding to say no to the extra project. | 4.47s | — | 4.47s | 843 (10%) | 1 | ok |
| 3 | sticker2 (glass) | at peace | You felt at peace after deciding to say no to the extra project. | 4.12s | — | 4.12s | 843 (10%) | 1 | ok |

## A quiet morning

> nothing big. just... woke up before everyone, made coffee, sat by the window and watched it get light. no phone. it was really quiet. i want more mornings like that.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker2 (glass) | peaceful | You woke up early, made coffee, and sat by the window, watching the light come on quietly, with no phone and a peaceful atmosphere. | 5.13s | — | 5.13s | 839 (10%) | 1 | ok |
| 2 | sticker2 (glass) | quiet peace | You woke up early, made coffee, and sat by the window, enjoying the peaceful light without any phone. | 4.50s | — | 4.50s | 835 (10%) | 1 | ok |
| 3 | sticker2 (glass) | quiet peace | you woke up early, made coffee, and watched the light come in quietly. | 3.91s | — | 3.91s | 833 (10%) | 1 | ok |

## Rainy commute, bad mood

> ugh. missed the bus by like ten seconds, it started pouring, my shoes are soaked. and then the next bus was full. i don't know. long day already and it's nine a.m.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker2 (glass) | frustrated | You missed the bus by ten seconds, it started pouring, your shoes are soaked, and the next bus was full. It's a long day already at nine a.m. | 4.33s | — | 4.33s | 862 (10%) | 1 | ok |
| 2 | sticker2 (glass) | frustration | You missed the bus by ten seconds, it started pouring, your shoes are soaked, and the next bus was full. You feel overwhelmed and exhausted at nine a.m. | 4.67s | — | 4.67s | 858 (10%) | 1 | ok |
| 3 | sticker2 (glass) | frustrated | You missed the bus by ten seconds, it started raining, your shoes are soaked, and the next bus was full. It’s a long day already, and it’s nine a.m. | 4.66s | — | 4.66s | 860 (10%) | 1 | ok |

## The dog at the park

> there was this dog at the park, like a tiny sausage dog, and it found a stick twice its size and it would not let go. it was dragging it everywhere. i laughed so hard a woman looked at me. made my whole afternoon.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker5 (gummy) | amused | You were amused by the tiny sausage dog dragging a stick twice its size. | 3.68s | — | 3.68s | 844 (10%) | 1 | ok |
| 2 | sticker5 (gummy) | playful joy | You laughed so hard while watching the dog's funny struggle at the park. | 3.54s | — | 3.54s | 848 (10%) | 1 | ok |
| 3 | sticker5 (gummy) | amused | You laughed so hard watching the dog drag the stick, enjoying the playful moment. | 4.06s | — | 4.06s | 846 (10%) | 1 | ok |

## Coffee with dad

> took dad to the new cafe on the corner. he tried oat milk for the first time. he did not like it. he made a face i've never seen before. we laughed about it the whole walk home.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker2 (glass) | disappointed | You saw your dad's face of disappointment when he tried oat milk and didn't like it. | 4.00s | — | 4.00s | 840 (10%) | 1 | ok |
| 2 | sticker2 (glass) | disappointed face | You felt disappointed when your dad made a face after trying oat milk for the first time. | 3.85s | — | 3.85s | 836 (10%) | 1 | ok |
| 3 | sticker2 (glass) | at peace | You felt at peace after seeing your dad's unique facial expression and laughing about his dislike for oat milk. | 6.33s | — | 6.33s | 842 (10%) | 1 | ok |

## Pasta at 10pm

> made pasta at like ten pm because why not. just butter and parmesan and way too much pepper. ate it on the couch watching old episodes. honestly perfect.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker2 (glass) | perfect | You made pasta at ten pm, ate it on the couch, and felt at peace. | 4.49s | — | 4.49s | 828 (10%) | 1 | ok |
| 2 | sticker2 (glass) | at peace | you made pasta late and ate it on the couch, feeling calm and content. | 4.51s | — | 4.51s | 826 (10%) | 1 | ok |
| 3 | sticker2 (glass) | peaceful | You made pasta at ten pm and ate it on the couch, feeling at peace. | 4.28s | — | 4.28s | 828 (10%) | 1 | ok |

## Grandma's recipe (bittersweet)

> i made nani's dal today. first time since she passed. i had her handwriting on the card, the little notes in the margins. it didn't taste exactly like hers but it was close. i cried a bit. it was nice though, like she was in the kitchen.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | — | — | May contain sensitive content | 0.59s | — | 0.59s | — | 0 | failed |
| 2 | — | — | May contain sensitive content | 0.56s | — | 0.56s | — | 0 | failed |
| 3 | — | — | May contain sensitive content | 0.61s | — | 0.61s | — | 0 | failed |

## Exam tomorrow

> exam tomorrow. i've done what i can i think. my brain feels full. trying to just go to bed early and not open the notes again. okay. okay. it's fine.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker2 (glass) | at peace | You feel calm and at peace despite the pressure of the exam. | 5.13s | — | 5.13s | 830 (10%) | 1 | ok |
| 2 | sticker2 (glass) | at peace | You're feeling at peace after trying your best for the exam. | 4.60s | — | 4.60s | 831 (10%) | 1 | ok |
| 3 | sticker2 (glass) | at peace | You feel relieved after trying your best for the exam. | 9.78s | — | 9.78s | 825 (10%) | 1 | ok |

## Sunset walk

> went for a walk after dinner and the sky went completely pink. like unreal pink. everyone on the street stopped to look up. i took like forty photos and none of them got it.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker2 (glass) | peaceful | you walked after dinner and the sky turned pink, a quiet and tender moment. | 5.78s | — | 5.78s | 834 (10%) | 1 | ok |
| 2 | sticker2 (glass) | peaceful | you walked under a surreal pink sky and felt a quiet peace as everyone stopped to look up. | 5.90s | — | 5.90s | 830 (10%) | 1 | ok |
| 3 | sticker2 (glass) | peace | You felt at peace while witnessing the unreal pink sky after a walk. | 4.63s | — | 4.63s | 828 (10%) | 1 | ok |

## Sixteen days in the new flat

> sixteen days in the new flat. today it finally smells like us? like our candles and our laundry. i unpacked the last box and put the plant on the shelf. it feels like home now.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker2 (glass) | home | You felt peace as you unpacked the last box and realized your flat now smelled like home. | 4.95s | — | 4.95s | 837 (10%) | 1 | ok |
| 2 | sticker2 (glass) | home | You feel at peace as your new flat starts to smell like home. | 5.30s | — | 5.30s | 829 (10%) | 1 | ok |
| 3 | sticker2 (glass) | home | You feel at peace as your new flat finally smells like you. | 4.95s | — | 4.95s | 827 (10%) | 1 | ok |

## Rambling, lots going on

> okay so a lot happened um. work was fine, kind of boring. then i bumped into priya at the station which was random, we got a drink. oh and the plant has a new leaf. and i finally booked the dentist. anyway yeah. good day i think? yeah, a good day.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker2 (glass) | at peace | You felt at peace after a mix of events. | 5.38s | — | 5.38s | 846 (10%) | 1 | ok |
| 2 | sticker2 (glass) | at peace | You found peace amidst the chaos of the day. | 4.98s | — | 4.98s | 845 (10%) | 1 | ok |
| 3 | sticker2 (glass) | at peace | You felt calm and content after a whirlwind of events. | 5.85s | — | 5.85s | 847 (10%) | 1 | ok |
