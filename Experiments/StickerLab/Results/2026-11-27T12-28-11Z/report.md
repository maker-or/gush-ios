# Sticker picks, on-device model (glass and vinyl limits widened)

2026-11-27T12-28-11Z · context 8192 tokens · instructions + tool schema 312 tokens · catalog 321 tokens · order: sticker1=candy, sticker2=glass, sticker3=vinyl, sticker4=chrome, sticker5=gummy · text length measured in words only · one retry for word-cap violations

```
runs: 45 · failed: 5
within the sticker's rules: 39/45
called the catalog tool: 42/45 · exactly once: 12 · kept calling, tool taken away: 17
word-limit retries: 12 · recovered: 10 · failed after retry: 2
first-pass time (includes any catalog fallback): median 4.01s · max 5.41s · 45 attempts
retry time alone: median 0.52s · max 0.89s · 12 attempts
total time for retried attempts: median 5.43s · max 5.91s · 12 attempts
total time for all attempts: median 4.03s · max 5.91s · 45 attempts · sum 181.68s
first-pass tokens for returned picks: mean 939 · max 1051 of 8192 (12%)
```

## Crying in the car (the good kind)

> okay so um i cried in the car this morning before work. but like the good kind? that song came on, the one from the wedding, and it just happened. i sat in the parking lot for a minute after. felt lighter honestly.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker1 (candy) | light (lime) | You felt a lightness after the tears in the car. | 3.21s | — | 3.21s | 974 (11%) | 1 | ok |
| 2 | sticker1 (candy) | lighter (lime) | You felt lighter after the song played in the car. | 3.52s | — | 3.52s | 966 (11%) | 1 | ok |
| 3 | sticker1 (candy) | lighter (lime) | You felt a sense of lightness after the tears, especially when the song played. | 3.35s | — | 3.35s | 976 (11%) | 1 | ok |

## Got the job

> I GOT IT. oh my god i got the job. they just called, i'm literally shaking. i've been waiting three weeks and i thought i bombed the second interview. i start in january. i have to call my mum.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker1 (candy) | shaking (lemon) | You're overwhelmed with joy after receiving the job offer. | 3.77s | — | 3.77s | 1030 (12%) | 2 | ok |
| 2 | sticker4 (chrome) | job / they called | You’re trembling with joy as the call confirms you’ve gotten the job after weeks of doubt. | 5.41s | 0.50s | 5.91s | 856 (10%) | 3, taken away | ok |
| 3 | sticker1 (candy) | excitement (cherry) | You're overwhelmed with joy as you realize you got the job after waiting three weeks. | 3.63s | — | 3.63s | 1034 (12%) | 2 | ok |

## Lunch with Sam

> had lunch with sam today at that little ramen place. we haven't properly caught up in like months. she said yes to the trip!! we're actually going to lisbon in march. still can't believe it.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker5 (gummy) | lisbon trip! | You finally agreed to the lisbon trip after months of silence. | 4.90s | — | 4.90s | 843 (10%) | 3, taken away | ok |
| 2 | sticker1 (candy) | excitement (cherry) | You feel thrilled about the upcoming trip to Lisbon after catching up with Sam. | 3.58s | — | 3.58s | 1033 (12%) | 2 | ok |
| 3 | sticker4 (chrome) | lisbon / we | you finally said yes to the trip and now you're heading to lisbon with sam | 4.67s | — | 4.67s | 845 (10%) | 3, taken away | ok |

## Back at the gym

> first time back at the gym in like six weeks. legs are jelly. i almost turned around in the car park but i went in. did the whole thing. i'm gonna be so sore tomorrow but whatever.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | gym / almost | You almost turned around in the car park but went in and did the whole thing. | 3.56s | 0.47s | 4.03s | 973 (11%) | 1 | ok |
| 2 | sticker4 (chrome) | gym / almost | You returned to the gym after six weeks, feeling sore but determined. | 3.19s | 0.54s | 3.73s | 966 (11%) | 1 | ok |
| 3 | sticker4 (chrome) | gym / me | You returned to the gym after six weeks and faced the discomfort of sore legs, but you did it. | 3.56s | — | 3.56s | 975 (11%) | 1 | ok |

## Said no to the extra project

> so i said no. to the extra project. my manager asked again and i just said i can't take it on right now. my heart was pounding. but she was totally fine about it?? why was i so scared. felt kind of great after.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | — | — | Sticker rules still failed after the word-limit retry. | 4.82s | 0.60s | 5.42s | 857 (10%) | 3, taken away | secondText has 3 words (max 2) |
| 2 | sticker4 (chrome) | no / felt fear | you said no to the extra project and felt a mix of fear and relief | 4.57s | 0.87s | 5.43s | 849 (10%) | 3, taken away | ok |
| 3 | sticker1 (candy) | relief (lemon) | You felt relief after saying no to the extra project and the pounding of your heart eased. | 4.01s | — | 4.01s | 1046 (12%) | 2 | ok |

## A quiet morning

> nothing big. just... woke up before everyone, made coffee, sat by the window and watched it get light. no phone. it was really quiet. i want more mornings like that.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | quiet / just us | You sat by the window as the light came on, enjoying the stillness without distractions. | 4.91s | 0.52s | 5.43s | 836 (10%) | 3, taken away | ok |
| 2 | sticker5 (gummy) | quiet mornings | You woke up early, made coffee, and watched the light come in—a peaceful start to the day. | 5.30s | — | 5.30s | 840 (10%) | 3, taken away | ok |
| 3 | sticker4 (chrome) | quiet / just us | You sat by the window as the light came on, wrapped in quiet and stillness. | 5.14s | 0.53s | 5.66s | 836 (10%) | 3, taken away | ok |

## Rainy commute, bad mood

> ugh. missed the bus by like ten seconds, it started pouring, my shoes are soaked. and then the next bus was full. i don't know. long day already and it's nine a.m.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | rush / no one | You felt the sudden rush of frustration as the day unfolded with every setback. | 5.11s | 0.51s | 5.62s | 839 (10%) | 3, taken away | ok |
| 2 | sticker1 (candy) | ugh (cherry) | You missed the bus by ten seconds, it started pouring, your shoes are soaked, and the next bus was full. | 3.80s | — | 3.80s | 1038 (12%) | 2 | ok |
| 3 | — | — | Sticker rules still failed after the word-limit retry. | 4.06s | 0.52s | 4.58s | 1045 (12%) | 2 | secondText has 3 words (max 2) |

## The dog at the park

> there was this dog at the park, like a tiny sausage dog, and it found a stick twice its size and it would not let go. it was dragging it everywhere. i laughed so hard a woman looked at me. made my whole afternoon.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker1 (candy) | joy (cherry) | You laughed so hard when the dog dragged a stick, making your afternoon special. | 3.73s | — | 3.73s | 1038 (12%) | 2 | ok |
| 2 | sticker1 (candy) | joy (cherry) | You laughed so hard when the tiny sausage dog dragged the stick, making your afternoon unforgettable. | 3.61s | — | 3.61s | 1042 (12%) | 2 | ok |
| 3 | sticker1 (candy) | joy (cherry) | You laughed so hard when the dog at the park found a stick twice its size and wouldn't let go, dragging it everywhere. | 4.07s | — | 4.07s | 1051 (12%) | 2 | ok |

## Coffee with dad

> took dad to the new cafe on the corner. he tried oat milk for the first time. he did not like it. he made a face i've never seen before. we laughed about it the whole walk home.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | cafe / dad laughed | You took your dad to the new cafe on the corner and he made a face, laughing about it the whole walk home. | 3.53s | — | 3.53s | 986 (12%) | 1 | ok |
| 2 | sticker4 (chrome) | cafe / dad laughed | You took dad to the new cafe on the corner and he made a face while trying oat milk for the first time. | 3.53s | — | 3.53s | 984 (12%) | 1 | ok |
| 3 | sticker4 (chrome) | walk / we laughed | you made a face but we laughed the whole way home | 4.77s | 0.53s | 5.30s | 841 (10%) | 3, taken away | ok |

## Pasta at 10pm

> made pasta at like ten pm because why not. just butter and parmesan and way too much pepper. ate it on the couch watching old episodes. honestly perfect.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker5 (gummy) | pasta perfect | You made pasta late, ate it on the couch, and found it perfect. | 4.56s | — | 4.56s | 832 (10%) | 3, taken away | ok |
| 2 | sticker1 (candy) | perfect (lime) | You made pasta at ten pm, ate it on the couch, and it was perfect. | 3.72s | — | 3.72s | 1022 (12%) | 2 | ok |
| 3 | sticker1 (candy) | cozy (lime) | You made pasta at ten pm and ate it on the couch, feeling cozy. | 3.57s | — | 3.57s | 1021 (12%) | 2 | ok |

## Grandma's recipe (bittersweet)

> i made nani's dal today. first time since she passed. i had her handwriting on the card, the little notes in the margins. it didn't taste exactly like hers but it was close. i cried a bit. it was nice though, like she was in the kitchen.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | — | — | May contain sensitive content | 0.38s | — | 0.38s | — | 0 | failed |
| 2 | — | — | May contain sensitive content | 0.39s | — | 0.39s | — | 0 | failed |
| 3 | — | — | May contain sensitive content | 0.38s | — | 0.38s | — | 0 | failed |

## Exam tomorrow

> exam tomorrow. i've done what i can i think. my brain feels full. trying to just go to bed early and not open the notes again. okay. okay. it's fine.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | event / i | you're pushing through the mental weight, choosing rest over more effort. | 4.92s | 0.50s | 5.42s | 843 (10%) | 3, taken away | ok |
| 2 | sticker1 (candy) | okay (lemon) | You’ve found a moment of peace despite the pressure of the exam. | 3.20s | — | 3.20s | 963 (11%) | 1 | ok |
| 3 | sticker1 (candy) | okay (lemon) | You feel a sense of relief as you acknowledge the stress of the exam and find peace in accepting things as they are. | 4.25s | — | 4.25s | 981 (11%) | 1 | ok |

## Sunset walk

> went for a walk after dinner and the sky went completely pink. like unreal pink. everyone on the street stopped to look up. i took like forty photos and none of them got it.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker1 (candy) | unreal (cherry) | You walked after dinner and the sky turned unreal pink, catching everyone's attention. | 4.17s | — | 4.17s | 1031 (12%) | 2 | ok |
| 2 | sticker1 (candy) | pink (cherry) | You walked after dinner and the sky turned unreal pink, capturing everyone’s attention with forty photos. | 4.04s | — | 4.04s | 1025 (12%) | 2 | ok |
| 3 | sticker1 (candy) | unreal pink | You walked after dinner and the sky turned unreal pink, catching everyone's gaze. | 4.83s | — | 4.83s | 832 (10%) | 3, taken away | needs a flavour |

## Sixteen days in the new flat

> sixteen days in the new flat. today it finally smells like us? like our candles and our laundry. i unpacked the last box and put the plant on the shelf. it feels like home now.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | home / us | you finally feel like home in the new flat, with the smell of candles and laundry. | 4.56s | — | 4.56s | 837 (10%) | 3, taken away | ok |
| 2 | sticker4 (chrome) | home / us | You finally feel like home after sixteen days in the new flat. | 4.60s | — | 4.60s | 837 (10%) | 3, taken away | ok |
| 3 | sticker4 (chrome) | home / us | You feel the warmth of belonging as your new space begins to feel like yours. | 4.63s | — | 4.63s | 843 (10%) | 3, taken away | ok |

## Rambling, lots going on

> okay so a lot happened um. work was fine, kind of boring. then i bumped into priya at the station which was random, we got a drink. oh and the plant has a new leaf. and i finally booked the dentist. anyway yeah. good day i think? yeah, a good day.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | morning / you did | you experienced a mix of mundane moments and small joys, finding peace in the day's events. | 4.85s | 0.89s | 5.74s | 867 (10%) | 3, taken away | ok |
| 2 | sticker1 (candy) | relief (lime) | You felt a sense of relief after everything unfolded. | 3.06s | — | 3.06s | 977 (11%) | 1 | ok |
| 3 | sticker1 (candy) | good (lemon) | You realized that despite a lot happening, you had a good day. | 3.29s | — | 3.29s | 986 (12%) | 1 | ok |

## Word-limit retries

| scenario | run | first text | first checks | retry text | outcome |
|---|---|---|---|---|---|
| got-the-job | 2 | the job / they called | text has 2 words (max 1) | job / they called | recovered |
| gym-back | 1 | gym / i almost turned around | secondText has 4 words (max 2) | gym / almost | recovered |
| gym-back | 2 | gym / i almost turned around | secondText has 4 words (max 2) | gym / almost | recovered |
| said-no | 1 | the no / she was fine | text has 2 words (max 1); secondText has 3 words (max 2) | no / she was okay | secondText has 3 words (max 2) |
| said-no | 2 | the no / i was scared | text has 2 words (max 1); secondText has 3 words (max 2) | no / felt fear | recovered |
| quiet-morning | 1 | the quiet / just us | text has 2 words (max 1) | quiet / just us | recovered |
| quiet-morning | 3 | the quiet / just us | text has 2 words (max 1) | quiet / just us | recovered |
| rainy-commute | 1 | the rush / no one | text has 2 words (max 1) | rush / no one | recovered |
| rainy-commute | 3 | bus / i feel overwhelmed | secondText has 3 words (max 2) | bus / i feel stressed | secondText has 3 words (max 2) |
| dad-cafe | 3 | the walk / we laughed | text has 2 words (max 1) | walk / we laughed | recovered |
| exam-nerves | 1 | the event / i | text has 2 words (max 1) | event / i | recovered |
| ramble | 1 | good day / you did | text has 2 words (max 1) | morning / you did | recovered |
