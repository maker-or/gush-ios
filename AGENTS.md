# Gush iOS

Use the MacBook Air for all iOS Simulator work. Never boot or run a simulator on the main Mac. Read [MACHINE.md](MACHINE.md) before updating the Air's app or using its simulator for builds, tests, screenshots, or recordings. Other worktrees share the Air, so always go through `Scripts/air.sh`; never rsync or build into another worktree's folder on the Air.

When wiring up on-device sticker generation, call `LanguageModelSession.prewarm()` as soon as voice recording starts. Let warm-up overlap recording, then send the transcript to the same session when it is ready.

## Committing

- Stage the files you changed by name: `git add path/to/File.swift`. Never `git add -A`, `git add .` or `git commit -a`, which sweep in anything else in the folder.
- Before every commit and push, read `git show --stat HEAD` (or `git diff --cached --stat`). If it lists files you didn't mean to change, or far more lines than the change needs, stop and fix it before pushing. A review-fix commit should be about as big as the fixes.
- In zsh, put remote addresses in braces or write them out: `"${AIR}:code2/gush-ios/"`, never `"$AIR:code2/..."`. zsh reads `:c` as a modifier, so rsync copies the repo into a local folder named like the host instead of to the Air. If a folder like that appears, delete it.
- After syncing to the Air, check the Air has the change (for example `grep` a line you edited) before trusting its build or test results.
- Turn on the pre-commit check once per clone: `git config core.hooksPath .githooks`. It runs [Scripts/check-stray-files.sh](Scripts/check-stray-files.sh), which pull requests also run in CI. Don't skip it with `--no-verify`.
