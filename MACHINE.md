# MacBook Air simulator

“Update the server” means sync this checkout to the MacBook Air, build there, then install and launch the app on its simulator.

| Setting | Value |
| --- | --- |
| SSH | `puji@psris-MacBook-Air.local` over Bonjour with a passwordless key on port 22 |
| Checkout on the Air | `~/code2/gush-ios` |
| Build cache on the Air | `~/Library/Caches/gush-ios-build` |
| Simulator | iPhone 18 Pro, iOS 27.2 |
| UDID | `E2F427B2-696F-411A-ABDC-D1A56BABFB38` |
| Second simulator | iPhone Duo, iOS 27.2, UDID `F454C1CD-3312-452B-B618-955F63E09406` |
| App bundle ID | `dev.pipper.gush` |

To target the iPhone Duo, set `device` to its UDID in the commands below. The Duo has two displays, so `simctl io screenshot` fails unless it names one: `--display=1` is the small outer screen (1398×2034) and `--display=3` is the large inner screen (2007×2853). Only the screen lit for the current posture shows the app; the other is black.

Use the designated simulator and check that it is already booted. Keep the Air responsive by running builds and tests one at a time and reusing the build for subsequent screen checks. The simulator UI is DeviceHub, located at `/Applications/Xcode.app/Contents/Applications/DeviceHub.app`.

## Update the app

From the main Mac, confirm the designated iPhone appears in the booted list.

```sh
ssh -o BatchMode=yes puji@psris-MacBook-Air.local 'xcrun simctl list devices booted'
```

Sync from the repository root. The exclusions keep Git metadata and local build output out of the transfer. `--delete` removes files the main Mac no longer has, so a file deleted here can't keep compiling into the Air's builds. `--checksum` compares contents, so a changed file with the same size and date still goes across.

```sh
rsync -az --checksum --delete -e 'ssh -o BatchMode=yes' \
  --exclude build/ --exclude .git/ --exclude .DS_Store --exclude xcuserdata/ \
  --exclude .build/ --exclude __pycache__/ --exclude Experiments/StickerLab/Results/ \
  ./ puji@psris-MacBook-Air.local:code2/gush-ios/
```

To confirm the Air builds exactly this checkout, do a dry run. It lists any files that differ, and says so if the comparison itself failed:

```sh
if changes=$(rsync -azn --checksum --delete -i -e 'ssh -o BatchMode=yes' \
  --exclude build/ --exclude .git/ --exclude .DS_Store --exclude xcuserdata/ \
  --exclude .build/ --exclude __pycache__/ --exclude Experiments/StickerLab/Results/ \
  ./ puji@psris-MacBook-Air.local:code2/gush-ios/); then
  printf '%s\n' "$changes" | grep -v -e '^\.d' -e '^$' || echo "The Air matches this checkout."
else
  echo "rsync failed, so nothing was compared." >&2
fi
```

Build once on the Air, install the resulting app, and launch it. Change `screen` to open a specific view. [RootView.swift](Gush/RootView.swift) defines the screen names.

```sh
ssh -o BatchMode=yes puji@psris-MacBook-Air.local 'bash -s' <<'REMOTE'
set -e
cd "$HOME/code2/gush-ios"
device=E2F427B2-696F-411A-ABDC-D1A56BABFB38
cache="$HOME/Library/Caches/gush-ios-build"
screen=home

xcodebuild -project Gush.xcodeproj -scheme Gush -configuration Debug \
  -destination "platform=iOS Simulator,id=$device" -derivedDataPath "$cache" -quiet build
xcrun simctl install "$device" "$cache/Build/Products/Debug-iphonesimulator/Gush.app"
xcrun simctl launch --terminate-running-process "$device" dev.pipper.gush -screen "$screen"
REMOTE
```

The update is complete when the build, install, and launch commands succeed. Allow about five seconds after a fresh install before capturing the screen.

## Capture the screen

Run these commands on the Air with `device` set to the UDID above. `--mask=black` includes the Dynamic Island and rounded corners in the screenshot. Stop video recording with SIGINT so the movie is finalized.

```sh
xcrun simctl io "$device" screenshot --mask=black /tmp/gush.png
xcrun simctl io "$device" recordVideo --codec=h264 --force /tmp/gush.mov &
recording_pid=$!
# Capture the interaction, then stop recording.
kill -INT "$recording_pid"
wait "$recording_pid"
```

Copy the requested capture back from the main Mac with `scp -o BatchMode=yes puji@psris-MacBook-Air.local:/tmp/gush.png .`.

## Connection problems

- **Connection refused.** Check Remote Login on the Air under System Settings → General → Sharing.
- **Operation timed out.** Retry SSH every 15 seconds for up to two minutes.
- **Build fails with "missing Metal Toolchain" right after the Air restarts.** The toolchain is installed but not loaded yet. Wait until `xcrun -f metal` finds it and the load average drops, then build again. Don't download it again.
- **The designated simulator is absent from the booted list.** Check the Air's simulator state before proceeding. Leave other devices shut down.
