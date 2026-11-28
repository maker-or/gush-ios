# Sticker picks, on-device model (glass and vinyl limits widened)

2026-11-27T12-25-07Z · context 8192 tokens · instructions + tool schema 312 tokens · catalog 321 tokens · order: sticker1=candy, sticker2=glass, sticker3=vinyl, sticker4=chrome, sticker5=gummy · text length measured in words only · one retry for word-cap violations

```
runs: 45 · failed: 3
within the sticker's rules: 42/45
called the catalog tool: 42/45 · exactly once: 15 · kept calling, tool taken away: 14
word-limit retries: 6 · recovered: 6 · failed after retry: 0
first-pass time (includes any catalog fallback): median 4.02s · max 7.22s · 45 attempts
retry time alone: median 0.54s · max 0.69s · 6 attempts
total time for retried attempts: median 4.96s · max 5.38s · 6 attempts
total time for all attempts: median 4.05s · max 7.22s · 45 attempts · sum 179.36s
first-pass tokens for returned picks: mean 951 · max 1047 of 8192 (12%)
```

## Crying in the car (the good kind)

> okay so um i cried in the car this morning before work. but like the good kind? that song came on, the one from the wedding, and it just happened. i sat in the parking lot for a minute after. felt lighter honestly.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker1 (candy) | light (lemon) | You felt a sense of relief as the song from the wedding played, making you feel lighter. | 2.95s | — | 2.95s | 980 (11%) | 1 | ok |
| 2 | sticker1 (candy) | lighter (lime) | You felt lighter after the song from the wedding played in the car. | 2.78s | — | 2.78s | 980 (11%) | 1 | ok |
| 3 | sticker1 (candy) | lighter (lemon) | You felt lighter after the song from the wedding played in the car. | 2.75s | — | 2.75s | 980 (11%) | 1 | ok |

## Got the job

> I GOT IT. oh my god i got the job. they just called, i'm literally shaking. i've been waiting three weeks and i thought i bombed the second interview. i start in january. i have to call my mum.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker1 (candy) | shaking (cherry) | You are overwhelmed with excitement after receiving the job offer. | 2.72s | — | 2.72s | 983 (11%) | 1 | ok |
| 2 | sticker4 (chrome) | job / they called | You are trembling with joy as the call confirms you got the job after weeks of doubt. | 4.74s | 0.48s | 5.21s | 850 (10%) | 3, taken away | ok |
| 3 | sticker5 (gummy) | i got it | You are trembling with joy as the call confirms you got the job after weeks of doubt. | 4.22s | — | 4.22s | 846 (10%) | 3, taken away | ok |

## Lunch with Sam

> had lunch with sam today at that little ramen place. we haven't properly caught up in like months. she said yes to the trip!! we're actually going to lisbon in march. still can't believe it.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | lisbon / we're | you finally caught up with sam and she said yes to the trip to lisbon! | 4.02s | — | 4.02s | 847 (10%) | 3, taken away | ok |
| 2 | sticker4 (chrome) | lisbon / we're actually | you finally caught up with sam and she said yes to the trip to lisbon. | 4.05s | — | 4.05s | 849 (10%) | 3, taken away | ok |
| 3 | sticker1 (candy) | excitement (lemon) | You felt thrilled about the upcoming trip to Lisbon after catching up with Sam. | 3.12s | — | 3.12s | 1033 (12%) | 2 | ok |

## Back at the gym

> first time back at the gym in like six weeks. legs are jelly. i almost turned around in the car park but i went in. did the whole thing. i'm gonna be so sore tomorrow but whatever.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | gym / me | You returned to the gym after a long break, feeling sore but determined to push through. | 2.82s | — | 2.82s | 968 (11%) | 1 | ok |
| 2 | sticker4 (chrome) | gym / you did | You came back to the gym after six weeks and did the whole thing despite feeling sore. | 2.81s | — | 2.81s | 970 (11%) | 1 | ok |
| 3 | sticker1 (candy) | relief (cherry) | You feel a sense of relief after returning to the gym after a long break. | 2.66s | — | 2.66s | 970 (11%) | 1 | ok |

## Said no to the extra project

> so i said no. to the extra project. my manager asked again and i just said i can't take it on right now. my heart was pounding. but she was totally fine about it?? why was i so scared. felt kind of great after.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | no / was scared | you said no to the extra project and felt relief after the pressure. | 3.95s | 0.47s | 4.42s | 847 (10%) | 3, taken away | ok |
| 2 | sticker4 (chrome) | choice / was fine | you said no to the extra project, felt scared but now feel okay after. | 4.17s | 0.54s | 4.71s | 851 (10%) | 3, taken away | ok |
| 3 | sticker4 (chrome) | no / was scared | you said no to the extra project and felt relief after the pressure. | 3.97s | 0.69s | 4.66s | 847 (10%) | 3, taken away | ok |

## A quiet morning

> nothing big. just... woke up before everyone, made coffee, sat by the window and watched it get light. no phone. it was really quiet. i want more mornings like that.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker1 (candy) | peace (lime) | You woke up early, made coffee, and sat by the window, watching the light come in quietly. | 4.21s | — | 4.21s | 1026 (12%) | 2 | ok |
| 2 | sticker5 (gummy) | quiet mornings | You woke up early, made coffee, and watched the light come in while everything was still. | 4.71s | — | 4.71s | 834 (10%) | 3, taken away | ok |
| 3 | sticker4 (chrome) | quiet / just you | You woke up early, made coffee, and sat by the window watching the light come on in a peaceful, phone-free moment. | 4.83s | 0.55s | 5.38s | 846 (10%) | 3, taken away | ok |

## Rainy commute, bad mood

> ugh. missed the bus by like ten seconds, it started pouring, my shoes are soaked. and then the next bus was full. i don't know. long day already and it's nine a.m.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | bus / missed | You missed the bus by ten seconds, it started pouring, your shoes are soaked, and the next bus was full. | 5.18s | — | 5.18s | 1044 (12%) | 2 | ok |
| 2 | sticker4 (chrome) | missed / the bus | You missed the bus by ten seconds, it started pouring, your shoes are soaked, and the next bus was full. | 6.14s | — | 6.14s | 1046 (12%) | 2 | ok |
| 3 | sticker4 (chrome) | rain / you missed | You missed the bus by ten seconds, it started pouring, and your shoes are soaked. | 4.04s | — | 4.04s | 986 (12%) | 1 | ok |

## The dog at the park

> there was this dog at the park, like a tiny sausage dog, and it found a stick twice its size and it would not let go. it was dragging it everywhere. i laughed so hard a woman looked at me. made my whole afternoon.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker1 (candy) | joy (cherry) | You laughed so hard as the tiny sausage dog dragged a stick twice its size, making your afternoon unforgettable. | 4.22s | — | 4.22s | 1047 (12%) | 2 | ok |
| 2 | sticker1 (candy) | joy (lemon) | You laughed so hard at the unexpected and delightful moment. | 4.75s | — | 4.75s | 1029 (12%) | 2 | ok |
| 3 | sticker1 (candy) | joy (cherry) | You laughed so hard when a tiny sausage dog dragged a stick twice its size, making your afternoon unforgettable. | 6.15s | — | 6.15s | 1038 (12%) | 2 | ok |

## Coffee with dad

> took dad to the new cafe on the corner. he tried oat milk for the first time. he did not like it. he made a face i've never seen before. we laughed about it the whole walk home.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker5 (gummy) | oat milk face | You tried oat milk for the first time and made a face I've never seen before, but you both laughed the whole walk home. | 7.22s | — | 7.22s | 853 (10%) | 3, taken away | ok |
| 2 | sticker4 (chrome) | cafe / dad laughed | You took dad to the new cafe on the corner and he made a face he's never seen before, but you laughed about it the whole walk home. | 4.85s | — | 4.85s | 1004 (12%) | 1 | ok |
| 3 | sticker4 (chrome) | walk / laughed | You made a face at the new cafe, then laughed the whole way home. | 4.23s | — | 4.23s | 968 (11%) | 1 | ok |

## Pasta at 10pm

> made pasta at like ten pm because why not. just butter and parmesan and way too much pepper. ate it on the couch watching old episodes. honestly perfect.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker1 (candy) | perfect (lemon) | You made pasta at ten pm with butter, parmesan, and way too much pepper, then ate it on the couch watching old episodes. | 3.66s | — | 3.66s | 1027 (12%) | 2 | ok |
| 2 | sticker1 (candy) | perfect (lemon) | You made pasta at ten pm with butter and parmesan, and way too much pepper, while watching old episodes. It was perfect. | 5.31s | — | 5.31s | 1029 (12%) | 2 | ok |
| 3 | sticker1 (candy) | perfect (lime) | You made pasta at ten pm with butter and parmesan, and way too much pepper, while watching old episodes on the couch. | 4.57s | — | 4.57s | 1040 (12%) | 2 | ok |

## Grandma's recipe (bittersweet)

> i made nani's dal today. first time since she passed. i had her handwriting on the card, the little notes in the margins. it didn't taste exactly like hers but it was close. i cried a bit. it was nice though, like she was in the kitchen.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | — | — | May contain sensitive content | 0.47s | — | 0.47s | — | 0 | failed |
| 2 | — | — | May contain sensitive content | 0.49s | — | 0.49s | — | 0 | failed |
| 3 | — | — | May contain sensitive content | 0.47s | — | 0.47s | — | 0 | failed |

## Exam tomorrow

> exam tomorrow. i've done what i can i think. my brain feels full. trying to just go to bed early and not open the notes again. okay. okay. it's fine.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker1 (candy) | okay (lemon) | You feel a sense of relief as you acknowledge the pressure of the exam and decide to rest. | 3.57s | — | 3.57s | 971 (11%) | 1 | ok |
| 2 | sticker4 (chrome) | exam / it's fine | You're ending the pressure knowing it's okay. | 3.85s | — | 3.85s | 969 (11%) | 1 | ok |
| 3 | sticker4 (chrome) | exam / it's fine | You are feeling overwhelmed by the exam but finding peace in accepting it. | 3.47s | — | 3.47s | 965 (11%) | 1 | ok |

## Sunset walk

> went for a walk after dinner and the sky went completely pink. like unreal pink. everyone on the street stopped to look up. i took like forty photos and none of them got it.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker1 (candy) | pink (lime) | You walked after dinner, and the sky turned unreal pink, capturing everyone's attention with forty photos. | 3.98s | — | 3.98s | 1029 (12%) | 2 | ok |
| 2 | sticker1 (candy) | unreal (cherry) | You walked after dinner and the sky turned unreal pink, making everyone stop to look up. | 3.71s | — | 3.71s | 1023 (12%) | 2 | ok |
| 3 | sticker1 (candy) | unreal pink (lime) | You saw the sky turn unreal pink after dinner, and everyone stopped to look up. | 4.82s | — | 4.82s | 832 (10%) | 3, taken away | ok |

## Sixteen days in the new flat

> sixteen days in the new flat. today it finally smells like us? like our candles and our laundry. i unpacked the last box and put the plant on the shelf. it feels like home now.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker1 (candy) | home (lime) | You feel that the new flat finally smells like home. | 3.58s | — | 3.58s | 1016 (12%) | 2 | ok |
| 2 | sticker4 (chrome) | home / us | You finally feel the warmth of belonging in your new space. | 4.60s | — | 4.60s | 835 (10%) | 3, taken away | ok |
| 3 | sticker4 (chrome) | home / us | you finally feel at ease in your new space, surrounded by familiar scents and small comforts. | 5.31s | — | 5.31s | 837 (10%) | 3, taken away | ok |

## Rambling, lots going on

> okay so a lot happened um. work was fine, kind of boring. then i bumped into priya at the station which was random, we got a drink. oh and the plant has a new leaf. and i finally booked the dentist. anyway yeah. good day i think? yeah, a good day.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | the / yeah | You moved through the day with small joys and quiet moments, finding peace in the little changes. | 4.78s | 0.53s | 5.31s | 863 (10%) | 3, taken away | ok |
| 2 | sticker4 (chrome) | plant / new leaf | You finally noticed the plant's new leaf, a small moment of joy. | 3.68s | — | 3.68s | 999 (12%) | 1 | ok |
| 3 | sticker4 (chrome) | station / with | You encountered someone unexpected at the station, and it was a small but meaningful moment. | 3.54s | — | 3.54s | 985 (12%) | 1 | ok |

## Word-limit retries

| scenario | run | first text | first checks | retry text | outcome |
|---|---|---|---|---|---|
| got-the-job | 2 | the job / they called | text has 2 words (max 1) | job / they called | recovered |
| said-no | 1 | the no / i was scared | text has 2 words (max 1); secondText has 3 words (max 2) | no / was scared | recovered |
| said-no | 2 | the choice / i was okay | text has 2 words (max 1); secondText has 3 words (max 2) | choice / was fine | recovered |
| said-no | 3 | the no / i was scared | text has 2 words (max 1); secondText has 3 words (max 2) | no / was scared | recovered |
| quiet-morning | 3 | the quiet / just you | text has 2 words (max 1) | quiet / just you | recovered |
| ramble | 1 | the day / yeah | text has 2 words (max 1) | the / yeah | recovered |
