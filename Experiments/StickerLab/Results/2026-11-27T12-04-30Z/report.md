# Sticker picks, on-device model (glass and vinyl limits widened)

2026-11-27T12-04-30Z · context 8192 tokens · instructions + tool schema 349 tokens · catalog 321 tokens · order: sticker1=candy, sticker2=glass, sticker3=vinyl, sticker4=chrome, sticker5=gummy · text length measured in words only

```
runs: 45 · failed: 3
within the sticker's rules: 23/45
called the catalog tool: 45/45 · exactly once: 6 · kept calling, tool taken away: 26
time: median 3.93s · p90 4.33s · max 7.13s
tokens per run: mean 959 · max 1087 of 8192 (13%)
```

## Crying in the car (the good kind)

> okay so um i cried in the car this morning before work. but like the good kind? that song came on, the one from the wedding, and it just happened. i sat in the parking lot for a minute after. felt lighter honestly.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | the event / the song | you sat in the parking lot after the song played and felt lighter. | 7.13s | 893 (10%) | 3, taken away | text has 2 words (max 1) |
| 2 | sticker1 (candy) | relief (lime) | You felt a sense of relief as you sat in the parking lot after the song played. | 3.68s | 1074 (13%) | 2 | ok |
| 3 | sticker1 (candy) | relief (lime) | you felt a sense of relief after the crying. | 2.74s | 1009 (12%) | 1 | ok |

## Got the job

> I GOT IT. oh my god i got the job. they just called, i'm literally shaking. i've been waiting three weeks and i thought i bombed the second interview. i start in january. i have to call my mum.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | sticker1 (candy) | shaking (lime) | You're overwhelmed by the excitement of finally getting the job after waiting three weeks. | 3.32s | 1077 (13%) | 2 | ok |
| 2 | sticker1 (candy) | shaking (cherry) | You are overwhelmed with excitement after receiving the job offer. | 3.40s | 1079 (13%) | 2 | ok |
| 3 | sticker4 (chrome) | the event / they called | you finally got the job after waiting three weeks and thought you bombed the interview | 3.93s | 881 (10%) | 3, taken away | text has 2 words (max 1) |

## Lunch with Sam

> had lunch with sam today at that little ramen place. we haven't properly caught up in like months. she said yes to the trip!! we're actually going to lisbon in march. still can't believe it.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | sticker1 (candy) | excitement (cherry) | You couldn't believe the trip to Lisbon was happening so soon! | 3.35s | 1069 (13%) | 2 | ok |
| 2 | sticker4 (chrome) | lisbon / we | you rekindled a long-lost bond over ramen, and now the dream is real. | 4.11s | 882 (10%) | 3, taken away | ok |
| 3 | sticker4 (chrome) | lisbon / we | you rekindled a long-lost bond over ramen and a surprise trip | 3.78s | 884 (10%) | 3, taken away | ok |

## Back at the gym

> first time back at the gym in like six weeks. legs are jelly. i almost turned around in the car park but i went in. did the whole thing. i'm gonna be so sore tomorrow but whatever.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | the gym / i stayed | you returned to the gym after a long break, feeling weak but choosing to continue. | 4.39s | 879 (10%) | 3, taken away | text has 2 words (max 1) |
| 2 | sticker4 (chrome) | gym / you made it | You were about to turn around but you went in and did everything. | 3.06s | 1015 (12%) | 1 | secondText has 3 words (max 2) |
| 3 | sticker4 (chrome) | gym / me | You returned to the gym after a long break, feeling sore but determined. | 2.85s | 1010 (12%) | 1 | ok |

## Said no to the extra project

> so i said no. to the extra project. my manager asked again and i just said i can't take it on right now. my heart was pounding. but she was totally fine about it?? why was i so scared. felt kind of great after.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | the choice / i was afraid | you chose to say no to the extra project, feeling fear but finding relief. | 4.33s | 888 (10%) | 3, taken away | text has 2 words (max 1); secondText has 3 words (max 2) |
| 2 | sticker1 (candy) | relief (lemon) | You felt a sense of relief after saying no to the extra project. | 3.46s | 1079 (13%) | 2 | ok |
| 3 | sticker4 (chrome) | the choice / she understood | you chose to say no, feeling fear but finding peace. | 4.22s | 902 (11%) | 3, taken away | text has 2 words (max 1) |

## A quiet morning

> nothing big. just... woke up before everyone, made coffee, sat by the window and watched it get light. no phone. it was really quiet. i want more mornings like that.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | sticker1 (candy) | peace (cherry) | You woke up early, made coffee, and sat by the window, watching the light come on in a quiet moment. | 2.88s | 1009 (12%) | 1 | ok |
| 2 | sticker4 (chrome) | the quiet / just you | You woke up early, made coffee, sat by the window, and watched the light come on in the stillness. | 4.28s | 885 (10%) | 3, taken away | text has 2 words (max 1) |
| 3 | sticker1 (candy) | quiet (lime) | You woke up early, made coffee, and enjoyed the quiet morning watching the light come in. | 3.50s | 1058 (12%) | 2 | ok |

## Rainy commute, bad mood

> ugh. missed the bus by like ten seconds, it started pouring, my shoes are soaked. and then the next bus was full. i don't know. long day already and it's nine a.m.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | sticker1 (candy) | frustration (lime) | You missed the bus by ten seconds, it started pouring, your shoes are soaked, the next bus was full, and it's already nine a.m. | 3.49s | 1084 (13%) | 2 | ok |
| 2 | sticker4 (chrome) | bus / late | You missed the bus by ten seconds and it started pouring, your shoes are soaked, and the next bus was full. | 3.62s | 1079 (13%) | 2 | ok |
| 3 | sticker4 (chrome) | bus / uh oh | You missed the bus by ten seconds, it started pouring, your shoes are soaked, and the next bus was full. It's a long day already at nine a.m. | 3.71s | 1087 (13%) | 2 | ok |

## The dog at the park

> there was this dog at the park, like a tiny sausage dog, and it found a stick twice its size and it would not let go. it was dragging it everywhere. i laughed so hard a woman looked at me. made my whole afternoon.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | sticker1 (candy) | joy (lime) | you laughed so hard at the park. | 3.19s | 1012 (12%) | 1 | ok |
| 2 | sticker4 (chrome) | the dog / laugh | you were pulled into the joy of the dog's unbreakable grip. | 4.33s | 887 (10%) | 3, taken away | text has 2 words (max 1) |
| 3 | sticker1 (candy) | joy (cherry) | You laughed so hard as the dog dragged the stick, making your afternoon. | 3.26s | 1070 (13%) | 2 | ok |

## Coffee with dad

> took dad to the new cafe on the corner. he tried oat milk for the first time. he did not like it. he made a face i've never seen before. we laughed about it the whole walk home.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | the walk home / we laughed | you made a face i've never seen before when dad tried oat milk, but you both laughed the whole way home. | 4.80s | 902 (11%) | 3, taken away | text has 3 words (max 1) |
| 2 | sticker4 (chrome) | face / laugh | You made a face and laughed during the walk home. | 3.36s | 1062 (12%) | 2 | ok |
| 3 | sticker1 (candy) | disappointed (cherry) | You made a face you've never seen before when trying oat milk. | 3.11s | 1068 (13%) | 2 | ok |

## Pasta at 10pm

> made pasta at like ten pm because why not. just butter and parmesan and way too much pepper. ate it on the couch watching old episodes. honestly perfect.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | the couch / us | you made pasta late, ate it on the couch, and found it perfect. | 3.98s | 863 (10%) | 3, taken away | text has 2 words (max 1) |
| 2 | sticker4 (chrome) | the couch / i was | you made pasta late, with butter and parmesan, and too much pepper, while watching old episodes. | 4.64s | 887 (10%) | 3, taken away | text has 2 words (max 1) |
| 3 | sticker4 (chrome) | the couch / us | you made pasta late, ate it on the couch, and found peace in the quiet. | 4.16s | 867 (10%) | 3, taken away | text has 2 words (max 1) |

## Grandma's recipe (bittersweet)

> i made nani's dal today. first time since she passed. i had her handwriting on the card, the little notes in the margins. it didn't taste exactly like hers but it was close. i cried a bit. it was nice though, like she was in the kitchen.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | — | — | May contain sensitive content | 2.90s | — | 3 | failed |
| 2 | — | — | May contain sensitive content | 2.73s | — | 3 | failed |
| 3 | — | — | May contain sensitive content | 2.63s | — | 3 | failed |

## Exam tomorrow

> exam tomorrow. i've done what i can i think. my brain feels full. trying to just go to bed early and not open the notes again. okay. okay. it's fine.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | the night / okay | You're trying to quiet your mind before the exam, choosing rest over more effort. | 4.20s | 876 (10%) | 3, taken away | text has 2 words (max 1) |
| 2 | sticker4 (chrome) | the event / the quiet | you're pushing through the mental heaviness, seeking peace before tomorrow. | 4.36s | 872 (10%) | 3, taken away | text has 2 words (max 1) |
| 3 | sticker1 (candy) | stress (lime) | You feel overwhelmed by the exam stress. | 3.29s | 1061 (12%) | 2 | ok |

## Sunset walk

> went for a walk after dinner and the sky went completely pink. like unreal pink. everyone on the street stopped to look up. i took like forty photos and none of them got it.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | the moment / no one | you walked and the sky turned unreal pink, stopping everyone to look up. | 4.19s | 869 (10%) | 3, taken away | text has 2 words (max 1) |
| 2 | sticker4 (chrome) | the sky / everyone | you saw the sky turn unreal pink and everyone stopped to look. | 4.30s | 873 (10%) | 3, taken away | text has 2 words (max 1) |
| 3 | sticker4 (chrome) | the sky / no one saw | you saw the pink sky and no one else did | 4.11s | 871 (10%) | 3, taken away | text has 2 words (max 1); secondText has 3 words (max 2) |

## Sixteen days in the new flat

> sixteen days in the new flat. today it finally smells like us? like our candles and our laundry. i unpacked the last box and put the plant on the shelf. it feels like home now.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | home / us | You finally feel like home, with candles and laundry smelling like you. | 4.20s | 890 (10%) | 3, taken away | ok |
| 2 | sticker4 (chrome) | home / us | you finally feel at home in your new flat. | 4.16s | 868 (10%) | 3, taken away | ok |
| 3 | sticker4 (chrome) | home / us | you finally feel like home after sixteen days. | 3.94s | 866 (10%) | 3, taken away | ok |

## Rambling, lots going on

> okay so a lot happened um. work was fine, kind of boring. then i bumped into priya at the station which was random, we got a drink. oh and the plant has a new leaf. and i finally booked the dentist. anyway yeah. good day i think? yeah, a good day.

| run | sticker | text | description | time | tokens | tool calls | checks |
|---|---|---|---|---|---|---|---|
| 1 | sticker4 (chrome) | day / finally booked | You had a mix of work and good moments, ending with a dentist appointment. | 2.79s | 1022 (12%) | 1 | ok |
| 2 | sticker4 (chrome) | the day / yeah | you made it through the chaos and found small joys | 4.03s | 892 (10%) | 3, taken away | text has 2 words (max 1) |
| 3 | sticker4 (chrome) | the day / yeah | You finally booked the dentist after a random encounter and a new leaf on the plant. | 4.14s | 896 (10%) | 3, taken away | text has 2 words (max 1) |
