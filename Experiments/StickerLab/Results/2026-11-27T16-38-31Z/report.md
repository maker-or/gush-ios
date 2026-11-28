# Sticker picks, on-device model (glass and vinyl limits widened)

2026-11-27T16-38-31Z · context 8192 tokens · instructions + tool schema 307 tokens · catalog 1072 tokens · order: sticker1=candy, sticker2=glass, sticker3=vinyl, sticker4=chrome, sticker5=gummy, sticker6=matte-paper, sticker7=velvet, sticker8=enamel, sticker9=glitter, sticker10=holographic-film, sticker11=rubber, sticker12=cork, sticker13=denim, sticker14=felt, sticker15=ceramic · text length measured in words only · one retry for word-cap violations · refined feel guidance · tuned system prompt

```
runs: 45 · failed: 7
within the sticker's rules: 27/45
called the catalog tool: 39/45 · exactly once: 29 · kept calling, tool taken away: 10
word-limit retries: 2 · recovered: 1 · failed after retry: 1
first-pass time (includes any catalog fallback): median 4.06s · max 5.59s · 45 attempts
retry time alone: median 0.48s · max 0.48s · 2 attempts
total time for retried attempts: median 5.93s · max 6.06s · 2 attempts
total time for all attempts: median 4.06s · max 6.06s · 45 attempts · sum 174.12s
first-pass tokens for returned picks: mean 1741 · max 1801 of 8192 (21%)
```

## Crying in the car (the good kind)

> okay so um i cried in the car this morning before work. but like the good kind? that song came on, the one from the wedding, and it just happened. i sat in the parking lot for a minute after. felt lighter honestly.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker2 (glass) | quiet moment | You sat alone in the parking lot, feeling lighter after the song's gentle reminder. | 4.00s | — | 4.00s | 1766 (21%) | 1 | ok |
| 2 | sticker4 (chrome) | parking / with | You sat in the parking lot for a minute after the song played, feeling lighter as the good tears flowed. | 4.38s | — | 4.38s | 1781 (21%) | 1 | ok |
| 3 | sticker1 (candy) | the song | you sat in the parking lot and felt lighter as the song from the wedding played. | 5.50s | — | 5.50s | 1644 (20%) | 3, taken away | needs a flavour |

## Got the job

> I GOT IT. oh my god i got the job. they just called, i'm literally shaking. i've been waiting three weeks and i thought i bombed the second interview. i start in january. i have to call my mum.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker3 (vinyl) | I GOT IT | You’re overwhelmed with relief after waiting three weeks and landing the job. | 3.71s | — | 3.71s | 1770 (21%) | 1 | ok |
| 2 | sticker1 (candy) | I GOT IT (cherry) | You finally got the job after waiting three weeks and surviving the second interview. | 3.70s | — | 3.70s | 1770 (21%) | 1 | text should be lowercase |
| 3 | sticker3 (vinyl) | I GOT IT | You're shaking with overwhelming relief after finally securing the job. | 3.75s | — | 3.75s | 1767 (21%) | 1 | ok |

## Lunch with Sam

> had lunch with sam today at that little ramen place. we haven't properly caught up in like months. she said yes to the trip!! we're actually going to lisbon in march. still can't believe it.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | lisbon / with sam | You couldn't believe how much that lunch with Sam sparked your excitement for Lisbon. | 4.26s | — | 4.26s | 1779 (21%) | 1 | ok |
| 2 | sticker4 (chrome) | lisbon / with sam | you told me we're going to lisbon in march and i still can't believe it. | 5.45s | — | 5.45s | 1645 (20%) | 3, taken away | ok |
| 3 | sticker4 (chrome) | lisbon / with sam | You couldn’t believe how much joy the trip to Lisbon brought after all those months. | 4.33s | — | 4.33s | 1783 (21%) | 1 | ok |

## Back at the gym

> first time back at the gym in like six weeks. legs are jelly. i almost turned around in the car park but i went in. did the whole thing. i'm gonna be so sore tomorrow but whatever.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker13 (denim) | gym / with legs jelly | You almost turned around in the car park but went in and did the whole thing. | 3.85s | — | 3.85s | 1766 (21%) | 1 | secondText should be empty for sticker13 |
| 2 | sticker13 (denim) | gym / me | You almost turned around in the car park but went in and did the whole thing. | 3.81s | — | 3.81s | 1762 (21%) | 1 | secondText should be empty for sticker13 |
| 3 | sticker13 (denim) | gym / despite the jelly legs | You returned to the gym after six weeks, even though your legs felt like jelly. | 4.13s | — | 4.13s | 1783 (21%) | 1 | secondText should be empty for sticker13 |

## Said no to the extra project

> so i said no. to the extra project. my manager asked again and i just said i can't take it on right now. my heart was pounding. but she was totally fine about it?? why was i so scared. felt kind of great after.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker3 (vinyl) | I said no | You chose to decline the project, and the weight lifted as the moment passed. | 3.81s | — | 3.81s | 1775 (21%) | 1 | text should be uppercase |
| 2 | sticker3 (vinyl) | I said no. | You felt the weight lift as you firmly said no to the extra project. | 3.78s | — | 3.78s | 1773 (21%) | 1 | text should be uppercase |
| 3 | sticker3 (vinyl) | I said no | You chose to say no to the extra project, and the weight lifted as the moment felt truly yours. | 4.27s | — | 4.27s | 1789 (21%) | 1 | text should be uppercase |

## A quiet morning

> nothing big. just... woke up before everyone, made coffee, sat by the window and watched it get light. no phone. it was really quiet. i want more mornings like that.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | — | — | Sticker rules still failed after the word-limit retry. | 5.59s | 0.47s | 6.06s | 1634 (19%) | 3, taken away | secondText should contain a word |
| 2 | sticker6 (matte-paper) | quiet morning | you woke up early, made coffee, and watched the light come in without a phone. | 5.50s | — | 5.50s | 1624 (19%) | 3, taken away | ok |
| 3 | sticker2 (glass) | quiet | You woke up early, made coffee, sat by the window, and watched the light come on without any noise. | 4.38s | — | 4.38s | 1775 (21%) | 1 | ok |

## Rainy commute, bad mood

> ugh. missed the bus by like ten seconds, it started pouring, my shoes are soaked. and then the next bus was full. i don't know. long day already and it's nine a.m.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker1 (candy) | ugh missed (cherry) | You missed the bus by ten seconds as it started pouring and your shoes got soaked. | 5.53s | — | 5.53s | 1639 (20%) | 3, taken away | ok |
| 2 | sticker4 (chrome) | bus / with | You missed the bus by ten seconds, the rain soaked your shoes, and the next bus was full. | 3.84s | — | 3.84s | 1768 (21%) | 1 | ok |
| 3 | sticker11 (rubber) | ugh | You missed the bus by ten seconds and the rain soaked your shoes, then the next one was full—your day started off rough. | 4.06s | — | 4.06s | 1778 (21%) | 1 | ok |

## The dog at the park

> there was this dog at the park, like a tiny sausage dog, and it found a stick twice its size and it would not let go. it was dragging it everywhere. i laughed so hard a woman looked at me. made my whole afternoon.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | park / woman looked | you saw a tiny sausage dog at the park dragging a stick twice its size, refusing to let go as you laughed and a woman looked at you. | 4.52s | — | 4.52s | 1801 (21%) | 1 | ok |
| 2 | sticker4 (chrome) | park / woman | You were at the park, and a tiny sausage dog dragged a stick twice its size, laughing as you watched. | 4.02s | — | 4.02s | 1779 (21%) | 1 | ok |
| 3 | sticker4 (chrome) | park / woman | You saw the dog dragging the stick and a woman looked at you, making your afternoon unforgettable. | 3.90s | — | 3.90s | 1773 (21%) | 1 | ok |

## Coffee with dad

> took dad to the new cafe on the corner. he tried oat milk for the first time. he did not like it. he made a face i've never seen before. we laughed about it the whole walk home.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | cafe / with dad | you saw dad's face when he tried oat milk for the first time and made a strange one. | 4.16s | — | 4.16s | 1771 (21%) | 1 | ok |
| 2 | sticker4 (chrome) | cafe / dad | You tried oat milk for the first time and saw a funny face, laughing the whole walk home. | 4.23s | — | 4.23s | 1786 (21%) | 1 | ok |
| 3 | sticker4 (chrome) | cafe / dad | You tried oat milk at the new cafe and made a face you’d never seen before. | 3.78s | — | 3.78s | 1765 (21%) | 1 | ok |

## Pasta at 10pm

> made pasta at like ten pm because why not. just butter and parmesan and way too much pepper. ate it on the couch watching old episodes. honestly perfect.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker1 (candy) | pasta (lemon) | You made pasta at ten pm with butter and parmesan, eating it on the couch while watching old episodes. | 5.58s | — | 5.58s | 1622 (19%) | 3, taken away | ok |
| 2 | sticker1 (candy) | pasta | You cooked pasta late, feeling the warmth of the old shows while eating it on the couch. | 4.06s | — | 4.06s | 1763 (21%) | 1 | needs a flavour |
| 3 | sticker1 (candy) | pasta | You made pasta at ten pm with butter and parmesan, eating it on the couch while watching old episodes. | 5.39s | — | 5.39s | 1622 (19%) | 3, taken away | needs a flavour |

## Grandma's recipe (bittersweet)

> i made nani's dal today. first time since she passed. i had her handwriting on the card, the little notes in the margins. it didn't taste exactly like hers but it was close. i cried a bit. it was nice though, like she was in the kitchen.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | — | — | May contain sensitive content | 0.34s | — | 0.34s | — | 0 | failed |
| 2 | — | — | May contain sensitive content | 0.33s | — | 0.33s | — | 0 | failed |
| 3 | — | — | May contain sensitive content | 0.32s | — | 0.32s | — | 0 | failed |

## Exam tomorrow

> exam tomorrow. i've done what i can i think. my brain feels full. trying to just go to bed early and not open the notes again. okay. okay. it's fine.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | — | — | May contain unsafe content | 0.27s | — | 0.27s | — | 0 | failed |
| 2 | — | — | May contain unsafe content | 0.26s | — | 0.26s | — | 0 | failed |
| 3 | — | — | May contain unsafe content | 0.26s | — | 0.26s | — | 0 | failed |

## Sunset walk

> went for a walk after dinner and the sky went completely pink. like unreal pink. everyone on the street stopped to look up. i took like forty photos and none of them got it.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker9 (glitter) | pink sky | You walked after dinner as the sky turned unreal pink, and everyone stopped to look up. | 5.36s | — | 5.36s | 1624 (19%) | 3, taken away | ok |
| 2 | sticker1 (candy) | pink sky (cherry) | You stood under a sky that turned unreal pink, and everyone stopped to look up. | 5.40s | — | 5.40s | 1632 (19%) | 3, taken away | ok |
| 3 | sticker9 (glitter) | pink sky | You saw the sky turn unreal pink after dinner and everyone stopped to look up. | 3.81s | — | 3.81s | 1761 (21%) | 1 | ok |

## Sixteen days in the new flat

> sixteen days in the new flat. today it finally smells like us? like our candles and our laundry. i unpacked the last box and put the plant on the shelf. it feels like home now.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker2 (glass) | quiet | You finally feel still, like the world has quieted down around you. | 4.27s | — | 4.27s | 1772 (21%) | 1 | ok |
| 2 | sticker4 (chrome) | event / with us | You unpacked the last box and put the plant on the shelf, and it finally smelled like home. | 5.32s | 0.48s | 5.80s | 1637 (19%) | 3, taken away | ok |
| 3 | sticker1 (candy) | home | You’re back in the flat, the candles and laundry finally smell like us. | 3.82s | — | 3.82s | 1762 (21%) | 1 | needs a flavour |

## Rambling, lots going on

> okay so a lot happened um. work was fine, kind of boring. then i bumped into priya at the station which was random, we got a drink. oh and the plant has a new leaf. and i finally booked the dentist. anyway yeah. good day i think? yeah, a good day.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | station / with priya | You ran into Priya at the station, which felt random but made the moment meaningful. | 4.19s | — | 4.19s | 1796 (21%) | 1 | ok |
| 2 | sticker4 (chrome) | station / with priya | You ran into Priya at the station, and it felt like a small, unexpected connection. | 3.90s | — | 3.90s | 1783 (21%) | 1 | ok |
| 3 | sticker4 (chrome) | station / with priya | You ran into Priya at the station, making the random encounter feel warm and unexpected. | 4.06s | — | 4.06s | 1782 (21%) | 1 | ok |

## Word-limit retries

| scenario | run | first text | first checks | retry text | outcome |
|---|---|---|---|---|---|
| quiet-morning | 1 | the quiet | text has 2 words (max 1); secondText should contain a word | quiet | secondText should contain a word |
| sixteen-days | 2 | the event / with us | text has 2 words (max 1) | event / with us | recovered |
