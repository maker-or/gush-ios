# Gush iOS

Use the MacBook Air for all iOS Simulator work. Never boot or run a simulator on the main Mac. Read [MACHINE.md](MACHINE.md) before updating the Air's app or using its simulator for builds, tests, screenshots, or recordings.

When wiring up on-device sticker generation, call `LanguageModelSession.prewarm()` as soon as voice recording starts. Let warm-up overlap recording, then send the transcript to the same session when it is ready.
