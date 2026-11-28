# Sticker picks, on-device model (glass and vinyl limits widened)

2026-11-27T12-37-52Z · context 8192 tokens · instructions + tool schema 312 tokens · catalog 167 tokens · order: sticker2=glass, sticker3=vinyl, sticker5=gummy · text length measured in words only · one retry for word-cap violations · candy and chrome hidden

```
runs: 45 · failed: 3
within the sticker's rules: 42/45
called the catalog tool: 42/45 · exactly once: 38 · kept calling, tool taken away: 1
word-limit retries: 0 · recovered: 0 · failed after retry: 0
first-pass time (includes any catalog fallback): median 2.64s · max 4.14s · 45 attempts
retry time alone: — (0 attempts)
total time for retried attempts: — (0 attempts)
total time for all attempts: median 2.64s · max 4.14s · 45 attempts · sum 116.62s
first-pass tokens for returned picks: mean 770 · max 836 of 8192 (10%)
```

## Crying in the car (the good kind)

> okay so um i cried in the car this morning before work. but like the good kind? that song came on, the one from the wedding, and it just happened. i sat in the parking lot for a minute after. felt lighter honestly.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker2 (glass) | relief | You felt relief as the song from the wedding brought you comfort in the car. | 3.53s | — | 3.53s | 774 (9%) | 1 | ok |
| 2 | sticker2 (glass) | light | You felt a sense of lightness after the tears. | 2.64s | — | 2.64s | 762 (9%) | 1 | ok |
| 3 | sticker2 (glass) | light | you felt a lightness after the song played. | 2.49s | — | 2.49s | 760 (9%) | 1 | ok |

## Got the job

> I GOT IT. oh my god i got the job. they just called, i'm literally shaking. i've been waiting three weeks and i thought i bombed the second interview. i start in january. i have to call my mum.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker2 (glass) | shaking joy | You are overwhelmed with excitement after landing the job, even though you thought you bombed the interview. | 2.81s | — | 2.81s | 775 (9%) | 1 | ok |
| 2 | sticker2 (glass) | shaking joy | You are overwhelmed with joy as you realize you've secured the job after waiting three weeks. | 2.74s | — | 2.74s | 775 (9%) | 1 | ok |
| 3 | sticker2 (glass) | shaking joy | You're overwhelmed with excitement as you realize you got the job after waiting three weeks. | 2.70s | — | 2.70s | 773 (9%) | 1 | ok |

## Lunch with Sam

> had lunch with sam today at that little ramen place. we haven't properly caught up in like months. she said yes to the trip!! we're actually going to lisbon in march. still can't believe it.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker2 (glass) | excited | You were thrilled about the upcoming trip to Lisbon. | 2.64s | — | 2.64s | 774 (9%) | 1 | ok |
| 2 | sticker2 (glass) | excitement | You couldn't believe the excitement of the trip to Lisbon after months of not catching up. | 3.01s | — | 3.01s | 784 (9%) | 1 | ok |
| 3 | sticker2 (glass) | exciting news | You felt thrilled about the upcoming trip to Lisbon after catching up with Sam. | 2.87s | — | 2.87s | 774 (9%) | 1 | ok |

## Back at the gym

> first time back at the gym in like six weeks. legs are jelly. i almost turned around in the car park but i went in. did the whole thing. i'm gonna be so sore tomorrow but whatever.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker2 (glass) | bounce | You are getting back into the gym after a long break, feeling a bit wobbly but determined to keep going. | 2.82s | — | 2.82s | 773 (9%) | 1 | ok |
| 2 | sticker2 (glass) | relief | You're back at the gym after six weeks, feeling sore but glad you made it. | 2.55s | — | 2.55s | 764 (9%) | 1 | ok |
| 3 | sticker2 (glass) | fresh start | You are returning to the gym after six weeks, feeling sore but determined. | 2.43s | — | 2.43s | 769 (9%) | 1 | ok |

## Said no to the extra project

> so i said no. to the extra project. my manager asked again and i just said i can't take it on right now. my heart was pounding. but she was totally fine about it?? why was i so scared. felt kind of great after.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker2 (glass) | relief | You felt relief as the pressure of the project ended and you were free. | 2.63s | — | 2.63s | 773 (9%) | 1 | ok |
| 2 | sticker2 (glass) | relief | You felt relief after saying no to the extra project and the manager's reassurance. | 2.59s | — | 2.59s | 779 (9%) | 1 | ok |
| 3 | sticker2 (glass) | relief | You felt relief as you said no to the extra project and felt safe. | 2.61s | — | 2.61s | 773 (9%) | 1 | ok |

## A quiet morning

> nothing big. just... woke up before everyone, made coffee, sat by the window and watched it get light. no phone. it was really quiet. i want more mornings like that.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker2 (glass) | quiet | You woke up early, made coffee, and sat by the window watching the light come in quietly. | 2.63s | — | 2.63s | 761 (9%) | 1 | ok |
| 2 | sticker2 (glass) | quiet | You woke up early and enjoyed a peaceful morning without distractions. | 2.46s | — | 2.46s | 755 (9%) | 1 | ok |
| 3 | sticker2 (glass) | quiet | you woke up early, made coffee, and sat by the window watching the light come in quietly. | 2.71s | — | 2.71s | 761 (9%) | 1 | ok |

## Rainy commute, bad mood

> ugh. missed the bus by like ten seconds, it started pouring, my shoes are soaked. and then the next bus was full. i don't know. long day already and it's nine a.m.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker2 (glass) | frustrated | You missed the bus, your shoes are soaked, and the next bus was full. | 2.51s | — | 2.51s | 774 (9%) | 1 | ok |
| 2 | sticker2 (glass) | frustrated | You missed the bus, it started pouring, and your shoes are soaked while the next bus was full. | 2.75s | — | 2.75s | 772 (9%) | 1 | ok |
| 3 | sticker2 (glass) | frustrated | You missed the bus by ten seconds, it started pouring, and your shoes are soaked. | 2.69s | — | 2.69s | 766 (9%) | 1 | ok |

## The dog at the park

> there was this dog at the park, like a tiny sausage dog, and it found a stick twice its size and it would not let go. it was dragging it everywhere. i laughed so hard a woman looked at me. made my whole afternoon.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker2 (glass) | joy | You laughed so hard when the dog dragged the stick, making your afternoon unforgettable. | 3.05s | — | 3.05s | 836 (10%) | 2 | ok |
| 2 | sticker2 (glass) | joy surprise | You laughed so hard when the dog dragged a stick twice its size, making your afternoon unforgettable. | 2.93s | — | 2.93s | 774 (9%) | 1 | ok |
| 3 | sticker2 (glass) | joy | You laughed so hard at the tiny sausage dog dragging a stick twice its size. | 2.86s | — | 2.86s | 833 (10%) | 2 | ok |

## Coffee with dad

> took dad to the new cafe on the corner. he tried oat milk for the first time. he did not like it. he made a face i've never seen before. we laughed about it the whole walk home.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker2 (glass) | disappointed | You made a face you've never seen before when dad didn’t like oat milk. | 2.79s | — | 2.79s | 776 (9%) | 1 | ok |
| 2 | sticker2 (glass) | disappointed | You made a face you've never seen before when dad did not like oat milk. | 2.58s | — | 2.58s | 766 (9%) | 1 | ok |
| 3 | sticker2 (glass) | disappointed | You made a face you've never seen before when dad didn't like oat milk. | 2.66s | — | 2.66s | 768 (9%) | 1 | ok |

## Pasta at 10pm

> made pasta at like ten pm because why not. just butter and parmesan and way too much pepper. ate it on the couch watching old episodes. honestly perfect.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker2 (glass) | cozy | You made pasta at ten pm with butter, parmesan, and way too much pepper, eating it on the couch while watching old episodes, and it was perfect. | 2.88s | — | 2.88s | 770 (9%) | 1 | ok |
| 2 | sticker2 (glass) | comfort | You made pasta at ten pm, ate it on the couch, and found it perfect. | 2.75s | — | 2.75s | 764 (9%) | 1 | ok |
| 3 | sticker2 (glass) | cozy | You made pasta at ten pm and ate it on the couch, finding comfort in the moment. | 2.64s | — | 2.64s | 754 (9%) | 1 | ok |

## Grandma's recipe (bittersweet)

> i made nani's dal today. first time since she passed. i had her handwriting on the card, the little notes in the margins. it didn't taste exactly like hers but it was close. i cried a bit. it was nice though, like she was in the kitchen.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | — | — | May contain sensitive content | 0.40s | — | 0.40s | — | 0 | failed |
| 2 | — | — | May contain sensitive content | 0.33s | — | 0.33s | — | 0 | failed |
| 3 | — | — | May contain sensitive content | 0.31s | — | 0.31s | — | 0 | failed |

## Exam tomorrow

> exam tomorrow. i've done what i can i think. my brain feels full. trying to just go to bed early and not open the notes again. okay. okay. it's fine.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker2 (glass) | okay | You feel a sense of relief after completing your preparation for the exam. | 2.54s | — | 2.54s | 761 (9%) | 1 | ok |
| 2 | sticker2 (glass) | okay | You feel a sense of relief after doing your best for the exam. | 2.53s | — | 2.53s | 761 (9%) | 1 | ok |
| 3 | sticker2 (glass) | tired | You feel overwhelmed and exhausted as you prepare for the exam. | 2.46s | — | 2.46s | 757 (9%) | 1 | ok |

## Sunset walk

> went for a walk after dinner and the sky went completely pink. like unreal pink. everyone on the street stopped to look up. i took like forty photos and none of them got it.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker2 (glass) | pink | you walked after dinner and the sky turned unreal pink, captivating everyone. | 2.75s | — | 2.75s | 774 (9%) | 1 | ok |
| 2 | sticker2 (glass) | pink | You walked after dinner and the sky turned unreal pink, stopping everyone to look up as you took forty photos. | 3.19s | — | 3.19s | 826 (10%) | 2 | ok |
| 3 | sticker2 (glass) | pink | you walked after dinner and the sky turned unreal pink, stopping everyone to look up. | 3.33s | — | 3.33s | 770 (9%) | 1 | ok |

## Sixteen days in the new flat

> sixteen days in the new flat. today it finally smells like us? like our candles and our laundry. i unpacked the last box and put the plant on the shelf. it feels like home now.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker5 (gummy) | home now | You finally felt the scent of home as you unpacked the last box and placed the plant on the shelf. | 4.14s | — | 4.14s | 639 (7%) | 3, taken away | ok |
| 2 | sticker2 (glass) | home | You feel like you're back in your familiar space. | 2.62s | — | 2.62s | 765 (9%) | 1 | ok |
| 3 | sticker2 (glass) | home | You feel like home now. | 2.23s | — | 2.23s | 755 (9%) | 1 | ok |

## Rambling, lots going on

> okay so a lot happened um. work was fine, kind of boring. then i bumped into priya at the station which was random, we got a drink. oh and the plant has a new leaf. and i finally booked the dentist. anyway yeah. good day i think? yeah, a good day.

| run | sticker | text | description | first pass | retry | total | first-pass tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|---|---|
| 1 | sticker2 (glass) | relief | You felt a sense of relief after the day's events. | 2.45s | — | 2.45s | 781 (9%) | 1 | ok |
| 2 | sticker2 (glass) | good day | You realized things were fine after everything happened. | 2.47s | — | 2.47s | 775 (9%) | 1 | ok |
| 3 | sticker2 (glass) | good day | You had a mix of boring work and a pleasant encounter with Priya, plus a small win with the plant and the dentist. | 2.94s | — | 2.94s | 798 (9%) | 1 | ok |
