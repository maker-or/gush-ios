# Gush design rule book

How we decide what goes on a Gush screen, how it looks, how it moves and how it brings people back.
Written 2026-12-15 from the Stripdown work and the decisions before it. When a rule here and a
mockup disagree, the rule wins until we change the rule.

## 1. Every element earns its place

1. Each element on a screen, visual or behavioural, names the behaviour it changes and the principle
   behind it. If it can't, cut it.
2. Say honestly how strong the evidence is. Strong: decades of replication. Moderate: real effect,
   smaller or context-dependent. Weak: popular but shaky (ego depletion, the "21 days to a habit"
   figure, Maslow-style pyramids). Never lean on a weak principle alone.
3. Gamify on purpose, Duolingo-style, never bolted on. Every reward points back at the real goal:
   talking about your day and coming back to relive it.
4. No dark patterns. No guilt trips, fake scarcity, shaming copy or punishment for a missed day. A
   streak or a mascot can be disappointed with you only in a warm, funny way, never a mean one.

### The principles we use, and where

| Principle | What it does in Gush | Evidence |
|---|---|---|
| Feedback / visibility of system status (Nielsen) | The crayon scribble draws while you talk, so you always know the phone hears you | Strong |
| Doherty threshold (respond in under ~400 ms) | Pressing the talk button answers at once: the mascot squashes, the button presses | Strong |
| Fitts's law | The talk button is big and sits under the thumb, bottom right | Strong |
| Hick's law | One main action per screen (talk); everything else is quiet | Strong |
| Goal-gradient effect | The day note counts down what's left today ("four more") | Moderate |
| Endowed progress | A day starts with progress already shown, not at zero | Moderate |
| Zeigarnik effect / open loops | Home always shows what's still owed today | Moderate (replication mixed; use it lightly) |
| IKEA effect | Talking makes something: the scribble drawing, the sticker | Moderate |
| Variable reward | Each sticker's style and words are a surprise; no spoilers before the reveal | Moderate |
| Loss aversion (streaks) | The flame streak, protected by freezes so one bad day doesn't wipe it out | Strong effect, handle ethically |
| Peak-end rule | The reveal and the goal-met moment are the peaks; endings are always warm | Moderate |
| Von Restorff (isolation) effect | Key words in the day note get their own colour | Strong |
| Aesthetic-usability effect | Handmade stickers and paper textures make the app feel cared for | Moderate |
| Jakob's law | Standard tab bar, standard gestures | Strong |
| Social proof / relatedness | Stickers go out into Messages | Moderate |

## 2. Brand

1. **Never describe the mechanic.** Never say "you talk, you get a sticker" anywhere. Sell the feeling.
2. **Visuals and copy each tell the story.** The image alone and the words alone must each carry the
   message. Offer several emotions, not one scenario.
3. **Build from Gush's own elements:** stickers, confetti, paper, the jaguar. Never invent foreign
   objects (cards, envelopes). Celebrations use the full screen.
4. **No spoilers before the reveal.** Every wrapper looks the same; no hint of shape, colour or size.
5. **Light only.** No dark theme. Home keeps its white page.
6. **No neon lime or yellow accents** on controls. The talk button is soft green.
7. **The top bar stays quiet:** flame streak and the chest, bare and muted. No candy up there.
8. **Onboarding uses SF Pro only**, never SF Rounded.

## 3. Type and copy

1. The day note is big, wide and bold (SF Pro Expanded): grey for most words, black for the words
   the day hangs on, colour for the key number or phrase, stretched words ("offff", "keeeep").
2. Left-aligned, no emoji for now (they're kept in the code behind a switch).
3. A highlighted phrase never breaks across lines.
4. Copy is warm and short. Write for someone tired at 11 pm, not a marketer.

## 4. Stickers

1. Stickers are handmade crafts: wax crayon, knitted wool, oil pastel, and more to come. Each style
   copies a real material's texture closely enough to be believed.
2. The theme (`StickerTheme`) sets every sticker's colours. Don't re-tint stickers to match a page.
3. Every style takes any short words, split into lines at "|" or spaces, and always draws the same
   words the same way (stable seeds, never `hashValue`).
4. Check the edge cases before calling a style done: one short word, a long phrase, letters that
   disappear under their neighbours (an "i" next to an "h"), and how it reads at small size.
5. Die-cut stickers get a white border; fabric patches (knit) are near-square, a little taller than
   wide, with the letters stretched to fill.
6. On Home, stickers are big, one under the other with room to breathe, never overlapping. Edges of
   scrolling areas fade softly into the day note and the tab bar; never a hard cut.

## 5. Motion

1. Design motion from the 12 principles of animation, polished to Duolingo's level: squash and
   stretch, anticipation, follow-through, slow in and out, arcs, appeal.
2. Motion always means something: feedback, a reward, or where to look next. Cut decoration.
3. Every animation respects Reduce Motion.
4. Loved and kept: the paper wave on landing. Gone for good: the dash field and the gem/flip ticket.
5. Waves over bouncing-icon loaders.

## 6. The mascot

1. A chubby watercolour black jaguar with a coral nose, deadpan. He's a style, not a theme: never
   force jungle or panther metaphors into the app.
2. He never just stands there. He reacts to context:
   - **time of day:** stretches and yawns in the morning, settles in the evening, sleepy late at night;
   - **progress today:** nudges toward the talk button while talks are owed, more eagerly as the day
     runs out, never nagging;
   - **goal met:** celebrates once, then relaxes, proud;
   - **freeze day:** snug and calm, shivering a little, with no guilt about the missed day;
   - **holding the talk button:** squashes down and leans in to listen.
3. He reinforces (rewards a talk, shows the app is listening); he never shames.
4. He'll be animated in Rive from layered art (separate head, eyes, eyelids, nose, mouth, ears, arms,
   body, tail, whiskers), driven by the app's context as state-machine inputs. Until then a
   placeholder acts the same moods with simple motion on the single picture.
5. His face must read at button size: eyes and expressions drawn large enough to see.

## 7. How we work

1. Iterate in the SwiftUI app, not in speculative Figma redesigns. Ask before any big speculative
   redesign; the flat riso "Riso Diary" direction was rejected and stays rejected.
2. Existing screens are explorations; design from the brief, not from what's there.
3. Cover edge cases unprompted: limits, short and long input, small screens, unclear copy.
4. Quick compile checks for small edits; run tests only after big changes.
5. Simulator work goes through `Scripts/air.sh` on the MacBook Air, never the main Mac.
