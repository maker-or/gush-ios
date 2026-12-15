# MacBook Air simulator

“Update the server” means `Scripts/air.sh run`: sync this checkout to the MacBook Air, build there, then install and launch the app on its simulator.

| Setting | Value |
| --- | --- |
| SSH | `puji@psris-MacBook-Air.local` over Bonjour with a passwordless key on port 22 |
| Checkout on the Air | `~/code2/gush-ios` (main), `~/code2/gush-ios-<worktree>-<hash>` (others) |
| Build cache on the Air | `~/Library/Caches/gush-ios-build`, `-<worktree>-<hash>` suffix for others |
| Simulator | iPhone 18 Pro, iOS 27.2 |
| UDID | `E2F427B2-696F-411A-ABDC-D1A56BABFB38` |
| Second simulator | iPhone Duo, iOS 27.2, UDID `F454C1CD-3312-452B-B618-955F63E09406` |
| App bundle ID | `dev.pipper.gush` |

Several worktrees share this one Air, so go through [`Scripts/air.sh`](Scripts/air.sh) rather than the raw commands. It gives each worktree its own checkout and build cache on the Air, named after the worktree folder plus a short hash of its path (`~/code2/gush-ios-<name>-<hash>`, `~/Library/Caches/gush-ios-build-<name>-<hash>`). The main checkout keeps `~/code2/gush-ios`. Builds, installs, screenshots and tests take one lock on the Air (`~/.gush-air-lock`), so one worktree uses it at a time and the others wait. That also keeps the Air responsive.

## Update the app

Run these from your checkout's root. `run` syncs, builds, installs and launches, then waits five seconds for the first screen. [RootView.swift](Gush/RootView.swift) defines the screen names.

```sh
Scripts/air.sh status          # lock holder and booted simulators
Scripts/air.sh run home        # sync + build + install + launch
Scripts/air.sh verify          # lists files that differ from the Air, or says it matches
```

Every worktree installs the same bundle ID, `dev.pipper.gush`, so the simulator shows whichever build ran last. Relaunch with `run` or `launch` before judging a screen. For several steps in a row (launch, interact, capture), hold the lock with `Scripts/air.sh lock` and release it with `Scripts/air.sh unlock` when done. Running commands keep the lock fresh; a lock untouched for 30 minutes counts as abandoned. Never `unlock --force` a lock another worktree holds unless `status` shows it's stale.

Set `AIR_DEVICE=duo` to target the iPhone Duo instead.

## Capture the screen and run tests

```sh
Scripts/air.sh screenshot shot.png                      # default: /tmp/gush-air-<name>.png
Scripts/air.sh test -only-testing:GushTests/StickerReturnTests
Scripts/air.sh exec 'xcrun simctl io "$device" recordVideo --codec=h264 --force /tmp/gush.mov & sleep 10; kill -INT $!; wait'
```

`exec` runs a command on the Air in this worktree's folder under the lock, with `$device` and `$cache` set. The Duo has two displays: `screenshot` uses `--display=1`, the small outer screen (1398×2034). Set `AIR_DISPLAY=3` for the large inner screen (2007×2853). Only the screen lit for the current posture shows the app; the other is black. Stop a video recording with SIGINT so the movie is finalized.

When you're finished with a worktree, `Scripts/air.sh clean` deletes its checkout and build cache on the Air.

## Connection problems

- **Connection refused.** Check Remote Login on the Air under System Settings → General → Sharing.
- **Operation timed out.** Retry SSH every 15 seconds for up to two minutes.
- **Build fails with "missing Metal Toolchain" right after the Air restarts.** The toolchain is installed but not loaded yet. Wait until `xcrun -f metal` finds it and the load average drops, then build again. Don't download it again.
- **The designated simulator is absent from the booted list.** Check the Air's simulator state before proceeding. Leave other devices shut down.
