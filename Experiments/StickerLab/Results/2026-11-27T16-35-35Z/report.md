# Sticker picks, on-device model (glass and vinyl limits widened)

2026-11-27T16-35-35Z · context 8192 tokens · instructions + tool schema 312 tokens · catalog 1072 tokens · order: sticker1=candy, sticker2=glass, sticker3=vinyl, sticker4=chrome, sticker5=gummy, sticker6=matte-paper, sticker7=velvet, sticker8=enamel, sticker9=glitter, sticker10=holographic-film, sticker11=rubber, sticker12=cork, sticker13=denim, sticker14=felt, sticker15=ceramic · text length measured in words only · one retry for word-cap violations · refined feel guidance

```
runs: 45 · failed: 3
within the sticker's rules: 35/45
called the catalog tool: 42/45 · exactly once: 40 · kept calling, tool taken away: 0
word-limit retries: 0 · recovered: 0 · failed after retry: 0
first-pass time (includes any catalog fallback): median 3.85s · max 4.37s · 45 attempts
retry time alone: — (0 attempts)
total time for retried attempts: — (0 attempts)
total time for all attempts: median 3.85s · max 4.37s · 45 attempts · sum 164.27s
first-pass tokens for returned picks: mean 1774 · max 1827 of 8192 (22%)
```

## Crying in the car (the good kind)

> okay so um i cried in the car this morning before work. but like the good kind? that song came on, the one from the wedding, and it just happened. i sat in the parking lot for a minute after. felt lighter honestly.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker2 (glass) | relief | You felt a quiet moment to yourself after the song played, lifting the emotional weight. | 4.02s | — | 4.02s | 1775 (21%) | 1 | ok |
| 2 | sticker2 (glass) | relief | You felt a quiet moment to yourself as the emotional weight lifted after the song. | 3.67s | — | 3.67s | 1773 (21%) | 1 | ok |
| 3 | sticker2 (glass) | relief | You felt a quiet moment to yourself as the emotional weight lifted. | 3.55s | — | 3.55s | 1767 (21%) | 1 | ok |

## Got the job

> I GOT IT. oh my god i got the job. they just called, i'm literally shaking. i've been waiting three weeks and i thought i bombed the second interview. i start in january. i have to call my mum.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker3 (vinyl) | JOB | You're overwhelmed with the joy of finally securing the job after waiting so long. | 3.81s | — | 3.81s | 1776 (21%) | 1 | ok |
| 2 | sticker4 (chrome) | job / mum | You're experiencing overwhelming relief as the opportunity to start a new chapter has arrived. | 3.82s | — | 3.82s | 1769 (21%) | 1 | ok |
| 3 | sticker3 (vinyl) | I GOT IT | You're overwhelmed with joy after finally securing the job. | 3.53s | — | 3.53s | 1770 (21%) | 1 | ok |

## Lunch with Sam

> had lunch with sam today at that little ramen place. we haven't properly caught up in like months. she said yes to the trip!! we're actually going to lisbon in march. still can't believe it.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | lisbon / sam | You two are reconnecting after months, and the excitement of the trip with Sam is making your heart race. | 4.00s | — | 4.00s | 1779 (21%) | 1 | ok |
| 2 | sticker4 (chrome) | lisbon / with sam | You shared a joyful moment with someone you care about, making the trip feel real. | 3.87s | — | 3.87s | 1771 (21%) | 1 | ok |
| 3 | sticker4 (chrome) | lisbon / with sam | You shared a joyful catch-up with Sam about an upcoming trip to Lisbon. | 3.85s | — | 3.85s | 1769 (21%) | 1 | ok |

## Back at the gym

> first time back at the gym in like six weeks. legs are jelly. i almost turned around in the car park but i went in. did the whole thing. i'm gonna be so sore tomorrow but whatever.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker13 (denim) | gym / did | You went back to the gym even though you almost turned around, showing your determination. | 3.84s | — | 3.84s | 1765 (21%) | 1 | secondText should be empty for sticker13 |
| 2 | sticker13 (denim) | gym / did | You came back to the gym after a break and didn't turn around, showing courage. | 3.93s | — | 3.93s | 1770 (21%) | 1 | secondText should be empty for sticker13 |
| 3 | sticker13 (denim) | gym / with | You nearly turned around in the car park but went in and did the whole thing. | 4.09s | — | 4.09s | 1779 (21%) | 1 | secondText should be empty for sticker13 |

## Said no to the extra project

> so i said no. to the extra project. my manager asked again and i just said i can't take it on right now. my heart was pounding. but she was totally fine about it?? why was i so scared. felt kind of great after.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker3 (vinyl) | I CAN'T | You felt the weight of the decision and held your ground with strength. | 3.94s | — | 3.94s | 1778 (21%) | 1 | ok |
| 2 | sticker1 (candy) | relief (cherry) | You felt a deep sense of relief when you chose to say no to the extra project. | 3.80s | — | 3.80s | 1780 (21%) | 1 | ok |
| 3 | sticker3 (vinyl) | I CAN'T | You felt a strong sense of relief as you set a boundary and avoided the extra project. | 3.88s | — | 3.88s | 1776 (21%) | 1 | ok |

## A quiet morning

> nothing big. just... woke up before everyone, made coffee, sat by the window and watched it get light. no phone. it was really quiet. i want more mornings like that.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker2 (glass) | quiet | You sat by the window and watched it get light, feeling the quiet around you. | 3.74s | — | 3.74s | 1764 (21%) | 1 | ok |
| 2 | sticker2 (glass) | quiet | You were alone in the silence, finding peace in the stillness. | 3.77s | — | 3.77s | 1756 (21%) | 1 | ok |
| 3 | sticker2 (glass) | quiet | You were alone with the quiet, letting the stillness wash over you. | 3.70s | — | 3.70s | 1758 (21%) | 1 | ok |

## Rainy commute, bad mood

> ugh. missed the bus by like ten seconds, it started pouring, my shoes are soaked. and then the next bus was full. i don't know. long day already and it's nine a.m.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker11 (rubber) | setback | You missed the bus by ten seconds, it started pouring, and your shoes are soaked, then the next bus was full. | 3.78s | — | 3.78s | 1781 (21%) | 1 | ok |
| 2 | sticker11 (rubber) | setback | You felt the weight of small struggles piling up as the day dragged on. | 3.71s | — | 3.71s | 1771 (21%) | 1 | ok |
| 3 | sticker11 (rubber) | setback | You missed the bus by ten seconds, the rain soaked your shoes, and the next bus was full, making the long day start at nine a.m. feel overwhelming. | 4.15s | — | 4.15s | 1791 (21%) | 1 | ok |

## The dog at the park

> there was this dog at the park, like a tiny sausage dog, and it found a stick twice its size and it would not let go. it was dragging it everywhere. i laughed so hard a woman looked at me. made my whole afternoon.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | park / woman | You shared an outing with someone who made your afternoon special. | 3.71s | — | 3.71s | 1769 (21%) | 1 | ok |
| 2 | sticker4 (chrome) | park / woman | You were made happy by the presence of a woman while watching the dog's funny antics at the park. | 4.16s | — | 4.16s | 1781 (21%) | 1 | ok |
| 3 | sticker4 (chrome) | park / woman | You were part of a joyful outing where someone’s presence made your afternoon unforgettable. | 3.94s | — | 3.94s | 1771 (21%) | 1 | ok |

## Coffee with dad

> took dad to the new cafe on the corner. he tried oat milk for the first time. he did not like it. he made a face i've never seen before. we laughed about it the whole walk home.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | cafe / dad | You took dad to the new cafe on the corner, and he made a face you've never seen before. | 3.75s | — | 3.75s | 1777 (21%) | 1 | ok |
| 2 | sticker4 (chrome) | cafe / with dad | You took dad to the new cafe on the corner, and he made a face you've never seen before, but you laughed about it the whole walk home. | 4.02s | — | 4.02s | 1789 (21%) | 1 | ok |
| 3 | sticker4 (chrome) | cafe / dad | You took your dad to a new cafe, and he reacted with surprise to oat milk, making you laugh on the way home. | 4.09s | — | 4.09s | 1783 (21%) | 1 | ok |

## Pasta at 10pm

> made pasta at like ten pm because why not. just butter and parmesan and way too much pepper. ate it on the couch watching old episodes. honestly perfect.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker1 (candy) | perfect (cherry) | You made a comforting meal and shared it with someone you care about. | 3.71s | — | 3.71s | 1751 (21%) | 1 | ok |
| 2 | sticker4 (chrome) | couch / old | You made a perfect meal together on the couch while watching old episodes. | 3.75s | — | 3.75s | 1755 (21%) | 1 | ok |
| 3 | sticker4 (chrome) | couch / old | You made pasta late at night and enjoyed it on the couch while watching old episodes. | 4.25s | — | 4.25s | 1813 (22%) | 2 | ok |

## Grandma's recipe (bittersweet)

> i made nani's dal today. first time since she passed. i had her handwriting on the card, the little notes in the margins. it didn't taste exactly like hers but it was close. i cried a bit. it was nice though, like she was in the kitchen.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | — | — | May contain sensitive content | 0.37s | — | 0.37s | — | 0 | failed |
| 2 | — | — | May contain sensitive content | 0.34s | — | 0.34s | — | 0 | failed |
| 3 | — | — | May contain sensitive content | 0.32s | — | 0.32s | — | 0 | failed |

## Exam tomorrow

> exam tomorrow. i've done what i can i think. my brain feels full. trying to just go to bed early and not open the notes again. okay. okay. it's fine.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | exam / okay | You've done your best, and that's enough. | 4.01s | — | 4.01s | 1762 (21%) | 1 | ok |
| 2 | sticker2 (glass) | okay | You feel like the weight of the exam has lifted, finding peace in the quiet moment. | 4.07s | — | 4.07s | 1827 (22%) | 2 | ok |
| 3 | sticker4 (chrome) | exam / with | You have done everything you could for the exam, and it feels like a heavy burden you carry alone. | 4.37s | — | 4.37s | 1782 (21%) | 1 | ok |

## Sunset walk

> went for a walk after dinner and the sky went completely pink. like unreal pink. everyone on the street stopped to look up. i took like forty photos and none of them got it.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker9 (glitter) | pink / sky with | You saw a stunning pink sky after dinner, and everyone stopped to look up with you. | 3.87s | — | 3.87s | 1763 (21%) | 1 | secondText should be empty for sticker9 |
| 2 | sticker9 (glitter) | unreal / sky | You walked after dinner and the sky turned completely pink, everyone stopped to look up, and you took forty photos but none captured it. | 4.08s | — | 4.08s | 1770 (21%) | 1 | secondText should be empty for sticker9 |
| 3 | sticker9 (glitter) | unreal pink / sky | you saw the unreal pink sky after dinner and everyone stopped to look up. | 3.69s | — | 3.69s | 1760 (21%) | 1 | secondText should be empty for sticker9 |

## Sixteen days in the new flat

> sixteen days in the new flat. today it finally smells like us? like our candles and our laundry. i unpacked the last box and put the plant on the shelf. it feels like home now.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | home / with us | You feel the warmth of your shared space finally coming alive around you. | 3.81s | — | 3.81s | 1767 (21%) | 1 | ok |
| 2 | sticker4 (chrome) | home / our together | You have finally felt the warmth of home, like your candles and laundry have found their place. | 3.86s | — | 3.86s | 1766 (21%) | 1 | ok |
| 3 | sticker12 (cork) | home / our | You finally feel like home, with the smell of candles and laundry. | 4.10s | — | 4.10s | 1771 (21%) | 1 | secondText should be empty for sticker12 |

## Rambling, lots going on

> okay so a lot happened um. work was fine, kind of boring. then i bumped into priya at the station which was random, we got a drink. oh and the plant has a new leaf. and i finally booked the dentist. anyway yeah. good day i think? yeah, a good day.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | station / with priya | You were reminded of a shared moment with someone who made the day feel more alive. | 3.99s | — | 3.99s | 1786 (21%) | 1 | ok |
| 2 | sticker4 (chrome) | station / with | You bumped into someone at the station and had a drink, making the moment feel meaningful. | 3.88s | — | 3.88s | 1785 (21%) | 1 | ok |
| 3 | sticker4 (chrome) | station / with priya | You bumped into someone unexpected, making the day feel more meaningful. | 3.69s | — | 3.69s | 1789 (21%) | 1 | ok |
