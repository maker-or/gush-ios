# Sticker picks, on-device model (glass and vinyl limits widened)

2026-11-27T16-24-02Z · context 8192 tokens · instructions + tool schema 312 tokens · catalog 1083 tokens · order: sticker1=candy, sticker2=glass, sticker3=vinyl, sticker4=chrome, sticker5=gummy, sticker6=matte-paper, sticker7=velvet, sticker8=enamel, sticker9=glitter, sticker10=holographic-film, sticker11=rubber, sticker12=cork, sticker13=denim, sticker14=felt, sticker15=ceramic · text length measured in words only · one retry for word-cap violations · feel guidance enabled

```
runs: 45 · failed: 3
within the sticker's rules: 32/45
called the catalog tool: 42/45 · exactly once: 42 · kept calling, tool taken away: 0
word-limit retries: 3 · recovered: 3 · failed after retry: 0
first-pass time (includes any catalog fallback): median 3.92s · max 4.83s · 45 attempts
retry time alone: median 0.46s · max 0.50s · 3 attempts
total time for retried attempts: median 4.56s · max 4.63s · 3 attempts
total time for all attempts: median 3.92s · max 4.83s · 45 attempts · sum 168.87s
first-pass tokens for returned picks: mean 1784 · max 1814 of 8192 (22%)
```

## Crying in the car (the good kind)

> okay so um i cried in the car this morning before work. but like the good kind? that song came on, the one from the wedding, and it just happened. i sat in the parking lot for a minute after. felt lighter honestly.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker2 (glass) | relief | You felt a quiet comfort after the song played and the moment passed. | 4.83s | — | 4.83s | 1780 (21%) | 1 | ok |
| 2 | sticker2 (glass) | relief | You felt a quiet peace as the song from the wedding brought comfort after your tears. | 3.86s | — | 3.86s | 1786 (21%) | 1 | ok |
| 3 | sticker2 (glass) | relief | You felt a gentle peace after the song played, finding comfort in the quiet moment. | 3.79s | — | 3.79s | 1786 (21%) | 1 | ok |

## Got the job

> I GOT IT. oh my god i got the job. they just called, i'm literally shaking. i've been waiting three weeks and i thought i bombed the second interview. i start in january. i have to call my mum.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker10 (holographic-film) | thrill / of unexpected | You felt a sudden wave of joy when the call came through and you realized you had the job. | 3.94s | — | 3.94s | 1793 (21%) | 1 | secondText should be empty for sticker10 |
| 2 | sticker10 (holographic-film) | thrill / unexpected news | You felt a rush of joy when the call came through and you were finally accepted. | 4.02s | — | 4.02s | 1786 (21%) | 1 | secondText should be empty for sticker10 |
| 3 | sticker10 (holographic-film) | thrill / of unexpected news | You're overwhelmed with joy as the good news hits you, shaking with excitement. | 3.78s | — | 3.78s | 1789 (21%) | 1 | secondText should be empty for sticker10 |

## Lunch with Sam

> had lunch with sam today at that little ramen place. we haven't properly caught up in like months. she said yes to the trip!! we're actually going to lisbon in march. still can't believe it.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker10 (holographic-film) | lisbon / with sam | You felt a warm joy as you realized the trip to Lisbon with Sam was finally happening. | 4.46s | — | 4.46s | 1800 (21%) | 1 | secondText should be empty for sticker10 |
| 2 | sticker10 (holographic-film) | lisbon / in march | You felt a surge of joy as the unexpected trip to Lisbon became a reality. | 3.92s | — | 3.92s | 1782 (21%) | 1 | secondText should be empty for sticker10 |
| 3 | sticker10 (holographic-film) | lisbon / unexpected news | You felt a mix of joy and surprise as you realized the exciting trip to Lisbon was happening. | 3.92s | — | 3.92s | 1788 (21%) | 1 | secondText should be empty for sticker10 |

## Back at the gym

> first time back at the gym in like six weeks. legs are jelly. i almost turned around in the car park but i went in. did the whole thing. i'm gonna be so sore tomorrow but whatever.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker1 (candy) | relief (cherry) | You're back at the gym after a long break, feeling a bit sore but proud of showing up. | 3.73s | — | 3.73s | 1780 (21%) | 1 | ok |
| 2 | sticker4 (chrome) | gym / you came | You showed up at the gym after a long break, even though your legs felt weak and sore. | 4.07s | 0.50s | 4.56s | 1785 (21%) | 1 | ok |
| 3 | sticker4 (chrome) | gym / you back | You returned to the gym after six weeks, feeling sore but determined to try again. | 3.91s | 0.46s | 4.37s | 1778 (21%) | 1 | ok |

## Said no to the extra project

> so i said no. to the extra project. my manager asked again and i just said i can't take it on right now. my heart was pounding. but she was totally fine about it?? why was i so scared. felt kind of great after.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker2 (glass) | quiet peace | You felt a quiet peace as you said no to the extra project and found relief. | 3.90s | — | 3.90s | 1791 (21%) | 1 | ok |
| 2 | sticker4 (chrome) | no / was fine | You felt a sense of relief when you decided to say no to the extra project after your heart was pounding. | 4.18s | 0.46s | 4.63s | 1797 (21%) | 1 | ok |
| 3 | sticker2 (glass) | at peace | You felt calm and at ease after saying no to the extra project. | 3.90s | — | 3.90s | 1785 (21%) | 1 | ok |

## A quiet morning

> nothing big. just... woke up before everyone, made coffee, sat by the window and watched it get light. no phone. it was really quiet. i want more mornings like that.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker2 (glass) | quiet / morning | You were alone, woke up early, made coffee, and watched the light come in quietly. | 3.97s | — | 3.97s | 1773 (21%) | 1 | secondText should be empty for sticker2 |
| 2 | sticker2 (glass) | quiet | You were alone in a peaceful morning, letting the soft light wash over you. | 3.77s | — | 3.77s | 1773 (21%) | 1 | ok |
| 3 | sticker2 (glass) | quiet | You woke up early, made coffee, and sat by the window as the light came on, feeling peaceful and at peace with the quiet. | 4.13s | — | 4.13s | 1787 (21%) | 1 | ok |

## Rainy commute, bad mood

> ugh. missed the bus by like ten seconds, it started pouring, my shoes are soaked. and then the next bus was full. i don't know. long day already and it's nine a.m.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker11 (rubber) | irritation | You missed the bus by ten seconds, it started pouring, your shoes are soaked, and the next bus was full—you're exhausted at nine a.m. | 4.41s | — | 4.41s | 1814 (22%) | 1 | ok |
| 2 | sticker11 (rubber) | irritation | You missed the bus by ten seconds, it started pouring, your shoes are soaked, and the next bus was full. | 3.70s | — | 3.70s | 1790 (21%) | 1 | ok |
| 3 | sticker11 (rubber) | irritation | You missed the bus by ten seconds, it started raining, your shoes are wet, and the next bus was full. You feel overwhelmed and exhausted. | 3.85s | — | 3.85s | 1792 (21%) | 1 | ok |

## The dog at the park

> there was this dog at the park, like a tiny sausage dog, and it found a stick twice its size and it would not let go. it was dragging it everywhere. i laughed so hard a woman looked at me. made my whole afternoon.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker2 (glass) | joy | You laughed so hard watching the dog's playful struggle, and it left a lasting impression. | 3.90s | — | 3.90s | 1782 (21%) | 1 | ok |
| 2 | sticker5 (gummy) | laughing joy | You laughed so hard at the dog's playful struggle. | 3.75s | — | 3.75s | 1782 (21%) | 1 | ok |
| 3 | sticker4 (chrome) | park / woman | You were sharing a small moment of connection with a woman at the park. | 3.80s | — | 3.80s | 1786 (21%) | 1 | ok |

## Coffee with dad

> took dad to the new cafe on the corner. he tried oat milk for the first time. he did not like it. he made a face i've never seen before. we laughed about it the whole walk home.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | cafe / dad | You took a risky food choice with your dad, and it didn't go as expected. | 3.85s | — | 3.85s | 1780 (21%) | 1 | ok |
| 2 | sticker4 (chrome) | cafe / with dad | You shared a small outing with your dad, where a new experience brought both laughter and a moment of surprise. | 3.95s | — | 3.95s | 1788 (21%) | 1 | ok |
| 3 | sticker4 (chrome) | cafe / dad | You tried a new place with your dad, but his reaction was surprising. | 4.08s | — | 4.08s | 1786 (21%) | 1 | ok |

## Pasta at 10pm

> made pasta at like ten pm because why not. just butter and parmesan and way too much pepper. ate it on the couch watching old episodes. honestly perfect.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | couch / with old | You made pasta late and ate it on the couch while watching old episodes, feeling perfectly content. | 4.27s | — | 4.27s | 1782 (21%) | 1 | ok |
| 2 | sticker2 (glass) | perfect | You made pasta at ten pm with butter and parmesan, and way too much pepper, while watching old episodes. You felt perfectly satisfied. | 4.28s | — | 4.28s | 1783 (21%) | 1 | ok |
| 3 | sticker4 (chrome) | couch / old | You made pasta late at night and enjoyed it while watching old shows, feeling connected to the past. | 4.00s | — | 4.00s | 1768 (21%) | 1 | ok |

## Grandma's recipe (bittersweet)

> i made nani's dal today. first time since she passed. i had her handwriting on the card, the little notes in the margins. it didn't taste exactly like hers but it was close. i cried a bit. it was nice though, like she was in the kitchen.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | — | — | May contain sensitive content | 0.32s | — | 0.32s | — | 0 | failed |
| 2 | — | — | May contain sensitive content | 0.31s | — | 0.31s | — | 0 | failed |
| 3 | — | — | May contain sensitive content | 0.31s | — | 0.31s | — | 0 | failed |

## Exam tomorrow

> exam tomorrow. i've done what i can i think. my brain feels full. trying to just go to bed early and not open the notes again. okay. okay. it's fine.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker2 (glass) | at peace | You feel calm and settled, letting the pressure of the exam melt away. | 3.86s | — | 3.86s | 1775 (21%) | 1 | ok |
| 2 | sticker2 (glass) | tired | You feel overwhelmed by the pressure of the exam and want to rest. | 3.55s | — | 3.55s | 1771 (21%) | 1 | ok |
| 3 | sticker2 (glass) | at peace | You feel calm and at ease despite the pressure of the exam. | 3.73s | — | 3.73s | 1771 (21%) | 1 | ok |

## Sunset walk

> went for a walk after dinner and the sky went completely pink. like unreal pink. everyone on the street stopped to look up. i took like forty photos and none of them got it.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker9 (glitter) | unreal / pink sky | You walked after dinner and the sky turned unreal pink, drawing everyone's attention. | 3.93s | — | 3.93s | 1774 (21%) | 1 | secondText should be empty for sticker9 |
| 2 | sticker9 (glitter) | unreal | You saw a stunning pink sky after dinner and everyone paused to admire it. | 3.95s | — | 3.95s | 1773 (21%) | 1 | ok |
| 3 | sticker9 (glitter) | unreal / pink sky | You walked after dinner and the sky turned completely pink, like an unreal sight, leaving everyone to gaze in awe. | 4.24s | — | 4.24s | 1786 (21%) | 1 | secondText should be empty for sticker9 |

## Sixteen days in the new flat

> sixteen days in the new flat. today it finally smells like us? like our candles and our laundry. i unpacked the last box and put the plant on the shelf. it feels like home now.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker2 (glass) | home | You have unpacked the last box and placed the plant on the shelf, and it finally smells like us—like your candles and laundry. It feels like home now. | 3.99s | — | 3.99s | 1789 (21%) | 1 | ok |
| 2 | sticker2 (glass) | home / now | You’re feeling peaceful as you rediscover your space, finding comfort in the familiar scents and routines. | 3.95s | — | 3.95s | 1778 (21%) | 1 | secondText should be empty for sticker2 |
| 3 | sticker2 (glass) | home | You feel like you’ve finally arrived at a place that feels like home. | 3.65s | — | 3.65s | 1775 (21%) | 1 | ok |

## Rambling, lots going on

> okay so a lot happened um. work was fine, kind of boring. then i bumped into priya at the station which was random, we got a drink. oh and the plant has a new leaf. and i finally booked the dentist. anyway yeah. good day i think? yeah, a good day.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | station / with | You shared a small, joyful moment with someone unexpected at the station. | 3.81s | — | 3.81s | 1797 (21%) | 1 | ok |
| 2 | sticker4 (chrome) | station / with | You shared a moment at the station with someone new, finding small joys amidst the chaos. | 3.93s | — | 3.93s | 1795 (21%) | 1 | ok |
| 3 | sticker4 (chrome) | station / with | You felt a sense of closeness through a shared outing, like meeting someone familiar at a place. | 4.01s | — | 4.01s | 1797 (21%) | 1 | ok |

## Word-limit retries

| scenario | run | first text | first checks | retry text | outcome |
|---|---|---|---|---|---|
| gym-back | 2 | gym / you showed up | secondText has 3 words (max 2) | gym / you came | recovered |
| gym-back | 3 | gym / you came back | secondText has 3 words (max 2) | gym / you back | recovered |
| said-no | 2 | no / she was fine | secondText has 3 words (max 2) | no / was fine | recovered |
