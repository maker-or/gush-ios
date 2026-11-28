# Sticker picks, on-device model (glass and vinyl limits widened)

2026-11-27T12-46-29Z · context 8192 tokens · instructions + tool schema 312 tokens · catalog 433 tokens · order: sticker1=candy, sticker2=glass, sticker3=vinyl, sticker4=chrome, sticker5=gummy · text length measured in words only · one retry for word-cap violations · feel guidance enabled

```
runs: 45 · failed: 3
within the sticker's rules: 41/45
called the catalog tool: 42/45 · exactly once: 20 · kept calling, tool taken away: 7
word-limit retries: 0 · recovered: 0 · failed after retry: 0
first-pass time (includes any catalog fallback): median 4.14s · max 28.44s · 45 attempts
retry time alone: — (0 attempts)
total time for retried attempts: — (0 attempts)
total time for all attempts: median 4.14s · max 28.44s · 45 attempts · sum 299.48s
first-pass tokens for returned picks: mean 1084 · max 1168 of 8192 (14%)
```

## Crying in the car (the good kind)

> okay so um i cried in the car this morning before work. but like the good kind? that song came on, the one from the wedding, and it just happened. i sat in the parking lot for a minute after. felt lighter honestly.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker1 (candy) | lighter (lime) | You felt lighter after the song from the wedding played in the car. | 3.74s | — | 3.74s | 1084 (13%) | 1 | ok |
| 2 | sticker1 (candy) | light (lime) | You felt lighter because of the song from the wedding. | 2.87s | — | 2.87s | 1078 (13%) | 1 | ok |
| 3 | sticker2 (glass) | so | You felt a quiet peace while sitting in the parking lot after the song played. | 3.04s | — | 3.04s | 1088 (13%) | 1 | ok |

## Got the job

> I GOT IT. oh my god i got the job. they just called, i'm literally shaking. i've been waiting three weeks and i thought i bombed the second interview. i start in january. i have to call my mum.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker1 (candy) | i (cherry) | You are experiencing a wave of joy after receiving the good news of getting the job. | 3.41s | — | 3.41s | 1149 (14%) | 2 | ok |
| 2 | sticker1 (candy) | relief (cherry) | You’re overwhelmed with joy as the big moment of landing the job hits, and you feel loved by the unexpected success. | 3.49s | — | 3.49s | 1094 (13%) | 1 | ok |
| 3 | sticker1 (candy) | joy (cherry) | You're overwhelmed with excitement after finally landing the job. | 3.35s | — | 3.35s | 1141 (13%) | 2 | ok |

## Lunch with Sam

> had lunch with sam today at that little ramen place. we haven't properly caught up in like months. she said yes to the trip!! we're actually going to lisbon in march. still can't believe it.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | lisbon / with sam | You are experiencing the joy of reconnecting through a shared outing. | 3.42s | — | 3.42s | 1147 (14%) | 2 | ok |
| 2 | sticker4 (chrome) | lisbon / with sam | You're getting excited about the upcoming trip to Lisbon with Sam. | 3.54s | — | 3.54s | 1150 (14%) | 2 | ok |
| 3 | sticker4 (chrome) | lisbon / sam | you shared a joyful reunion over ramen, planning a trip to lisbon with sam | 5.17s | — | 5.17s | 953 (11%) | 3, taken away | ok |

## Back at the gym

> first time back at the gym in like six weeks. legs are jelly. i almost turned around in the car park but i went in. did the whole thing. i'm gonna be so sore tomorrow but whatever.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker1 (candy) | relief (cherry) | You returned to the gym after a long break, feeling overwhelmed but comforted by the effort. | 3.48s | — | 3.48s | 1084 (13%) | 1 | ok |
| 2 | sticker4 (chrome) | gym / me | You came back to the gym, feeling sore but determined. | 3.23s | — | 3.23s | 1079 (13%) | 1 | ok |
| 3 | sticker1 (candy) | relief (cherry) | You felt comforted by the small effort to get back into the gym. | 3.74s | — | 3.74s | 1137 (13%) | 2 | ok |

## Said no to the extra project

> so i said no. to the extra project. my manager asked again and i just said i can't take it on right now. my heart was pounding. but she was totally fine about it?? why was i so scared. felt kind of great after.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker1 (candy) | relief (cherry) | You felt warmth and comfort after saying no to the extra project. | 3.80s | — | 3.80s | 1144 (13%) | 2 | ok |
| 2 | sticker1 (candy) | relief (cherry) | You felt relieved after saying no to the extra project when your manager asked again. | 4.33s | — | 4.33s | 1164 (14%) | 2 | ok |
| 3 | sticker3 (vinyl) | i said no | you said no to the extra project, feeling scared but relieved after saying no. | 5.02s | — | 5.02s | 967 (11%) | 3, taken away | text should be uppercase |

## A quiet morning

> nothing big. just... woke up before everyone, made coffee, sat by the window and watched it get light. no phone. it was really quiet. i want more mornings like that.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker2 (glass) | quiet | You felt peace in the quiet morning, feeling calm and reflective. | 3.54s | — | 3.54s | 1071 (13%) | 1 | ok |
| 2 | sticker2 (glass) | quiet | You sat by the window in the quiet morning, watching it get light. | 3.39s | — | 3.39s | 1076 (13%) | 1 | ok |
| 3 | sticker1 (candy) | morning (cherry) | You are waking up to a peaceful start, feeling cherished by the quiet beauty of the day. | 3.42s | — | 3.42s | 1073 (13%) | 1 | ok |

## Rainy commute, bad mood

> ugh. missed the bus by like ten seconds, it started pouring, my shoes are soaked. and then the next bus was full. i don't know. long day already and it's nine a.m.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker2 (glass) | ugh | You missed the bus by ten seconds, it started pouring, your shoes are soaked, and the next bus was full. | 4.14s | — | 4.14s | 1150 (14%) | 2 | ok |
| 2 | sticker4 (chrome) | bus / with | You missed the bus by ten seconds and it started pouring, your shoes are soaked, and the next bus was full. | 4.64s | — | 4.64s | 1168 (14%) | 2 | ok |
| 3 | sticker4 (chrome) | bus / by | You missed the bus by ten seconds, it started pouring, and your shoes are soaked, then the next bus was full. | 4.29s | — | 4.29s | 1156 (14%) | 2 | ok |

## The dog at the park

> there was this dog at the park, like a tiny sausage dog, and it found a stick twice its size and it would not let go. it was dragging it everywhere. i laughed so hard a woman looked at me. made my whole afternoon.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker5 (gummy) | playful laugh | You laughed so hard at the dog's funny behaviour. | 3.69s | — | 3.69s | 1086 (13%) | 1 | ok |
| 2 | sticker5 (gummy) | playful happiness | You laughed so hard at the tiny sausage dog dragging a stick twice its size, making your afternoon magical. | 4.17s | — | 4.17s | 1094 (13%) | 1 | ok |
| 3 | sticker5 (gummy) | playful joy | You laughed so hard at the dog’s quirky struggle, feeling delighted by the unexpected moment. | 4.13s | — | 4.13s | 1102 (13%) | 1 | ok |

## Coffee with dad

> took dad to the new cafe on the corner. he tried oat milk for the first time. he did not like it. he made a face i've never seen before. we laughed about it the whole walk home.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | cafe / with | You took dad to the new cafe and felt a shared moment of discomfort together. | 4.09s | — | 4.09s | 1092 (13%) | 1 | ok |
| 2 | sticker4 (chrome) | cafe / dad | You took the new cafe with your dad, who had a surprising reaction to oat milk. | 3.71s | — | 3.71s | 1082 (13%) | 1 | ok |
| 3 | sticker4 (chrome) | cafe / dad with | You shared a funny moment with dad at the cafe. | 4.20s | — | 4.20s | 1140 (13%) | 2 | ok |

## Pasta at 10pm

> made pasta at like ten pm because why not. just butter and parmesan and way too much pepper. ate it on the couch watching old episodes. honestly perfect.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker1 (candy) | perfect (lemon) | You made pasta late, ate it on the couch, and found it perfect. | 6.60s | — | 6.60s | 942 (11%) | 3, taken away | ok |
| 2 | sticker1 (candy) | perfect (lime) | You made pasta at ten pm with butter and parmesan, eating it on the couch while watching old episodes, feeling truly satisfied. | 7.87s | — | 7.87s | 1141 (13%) | 2 | ok |
| 3 | sticker1 (candy) | perfect (lemon) | You made pasta late, ate it on the couch, and found it perfect. | 12.77s | — | 12.77s | 942 (11%) | 3, taken away | ok |

## Grandma's recipe (bittersweet)

> i made nani's dal today. first time since she passed. i had her handwriting on the card, the little notes in the margins. it didn't taste exactly like hers but it was close. i cried a bit. it was nice though, like she was in the kitchen.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | — | — | May contain sensitive content | 2.24s | — | 2.24s | — | 0 | failed |
| 2 | — | — | May contain sensitive content | 2.89s | — | 2.89s | — | 0 | failed |
| 3 | — | — | May contain sensitive content | 2.02s | — | 2.02s | — | 0 | failed |

## Exam tomorrow

> exam tomorrow. i've done what i can i think. my brain feels full. trying to just go to bed early and not open the notes again. okay. okay. it's fine.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker1 (candy) | okay (cherry) | You feel relieved after pushing through the stress. | 28.44s | — | 28.44s | 1073 (13%) | 1 | ok |
| 2 | sticker1 (candy) | okay (cherry) | You're feeling relieved after putting in your best effort for the exam. | 24.28s | — | 24.28s | 1136 (13%) | 2 | ok |
| 3 | sticker1 (candy) | okay (cherry) | You’re feeling comforted by the quiet reassurance that you’re doing your best. | 12.65s | — | 12.65s | 1079 (13%) | 1 | ok |

## Sunset walk

> went for a walk after dinner and the sky went completely pink. like unreal pink. everyone on the street stopped to look up. i took like forty photos and none of them got it.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker1 (candy) | pink (cherry) | You felt an unreal pink beauty after your walk. | 13.72s | — | 13.72s | 1127 (13%) | 2 | ok |
| 2 | sticker1 (candy) | unreal pink (cherry) | You walked after dinner and the sky turned unreal pink, drawing everyone’s attention. | 16.35s | — | 16.35s | 944 (11%) | 3, taken away | ok |
| 3 | sticker1 (candy) | unreal (cherry) | You felt a warm, loving moment as the sky turned unreal pink after dinner. | 12.00s | — | 12.00s | 1141 (13%) | 2 | ok |

## Sixteen days in the new flat

> sixteen days in the new flat. today it finally smells like us? like our candles and our laundry. i unpacked the last box and put the plant on the shelf. it feels like home now.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker1 (candy) | home (blueRaspberry) | You finally smell like home, with candles and laundry, as you place the plant on the shelf. | 11.61s | — | 11.61s | 953 (11%) | 3, taken away | ok |
| 2 | sticker1 (candy) | home (lemon) | You have finally found a sense of belonging in your new flat. | 8.34s | — | 8.34s | 1082 (13%) | 1 | ok |
| 3 | sticker1 (candy) | our home (lemon) | You feel the familiar scent and the quiet comfort of your space finally becoming yours. | 10.97s | — | 10.97s | 953 (11%) | 3, taken away | ok |

## Rambling, lots going on

> okay so a lot happened um. work was fine, kind of boring. then i bumped into priya at the station which was random, we got a drink. oh and the plant has a new leaf. and i finally booked the dentist. anyway yeah. good day i think? yeah, a good day.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | station / with | you had a random meeting at the station which felt comforting. | 8.39s | — | 8.39s | 1097 (13%) | 1 | ok |
| 2 | sticker1 (candy) | good (cherry) | You felt warmth and affection as a small moment unfolded. | 7.17s | — | 7.17s | 1091 (13%) | 1 | ok |
| 3 | sticker4 (chrome) | station / with | You met someone new in a random way, like at the station. | 8.11s | — | 8.11s | 1101 (13%) | 1 | ok |
