#!/usr/bin/env bash
# Runs Gush on the MacBook Air's simulator without stepping on other worktrees.
#
# Each worktree gets its own checkout and build cache on the Air, named after the
# worktree folder plus a short hash of its path, so two worktrees with the same
# folder name don't share one (`~/code2/gush-ios-<name>-<hash>`,
# `~/Library/Caches/gush-ios-build-<name>-<hash>`). The main checkout keeps the
# original `~/code2/gush-ios` paths. Builds, installs, screenshots and tests take
# one lock on the Air, so only one command uses the Air at a time. The others wait
# and print who holds it.
#
#   Scripts/air.sh status                 who holds the lock, booted simulators, this worktree's paths
#   Scripts/air.sh sync                   copy this checkout to its own folder on the Air
#   Scripts/air.sh verify                 list files that differ between this checkout and the Air
#   Scripts/air.sh run [screen] [args]    sync, build, install and launch (screen defaults to home;
#                                         extra args go to the app, e.g. run home -homeLayout whip)
#   Scripts/air.sh launch [screen] [args] relaunch the last build without rebuilding
#   Scripts/air.sh screenshot [file]      copy a screenshot to this Mac (default: /tmp/gush-air-<name>.png)
#   Scripts/air.sh test [xcodebuild args] sync and run tests, e.g. -only-testing:GushTests/StickerReturnTests
#   Scripts/air.sh lock                   keep the lock across several commands (e.g. launch, tap, screenshot)
#   Scripts/air.sh unlock                 release it; only the worktree that holds it can, unless --force
#   Scripts/air.sh exec 'command'         run a shell command on the Air, in this worktree's folder, under the lock
#   Scripts/air.sh clean                  delete this worktree's checkout and build cache on the Air
#
# Environment:
#   AIR_DEVICE   iphone (default), duo, or a simulator UDID
#   AIR_DISPLAY  for the Duo's screenshots: 1 = outer screen (default), 3 = inner screen
#   AIR_WAIT     minutes to wait for the lock before giving up (default 20)
#
# Every app install replaces the one before it: all worktrees share the bundle ID
# `dev.pipper.gush`, so the app's saved data belongs to whichever build ran last.
# Relaunch with `run` or `launch` before judging a screen, or hold the lock.
set -euo pipefail

AIR=puji@psris-MacBook-Air.local
SSH=(ssh -o BatchMode=yes -o ConnectTimeout=15)

root=$(git rev-parse --show-toplevel)
cd "$root"
folder=$(basename "$root")
# the main checkout is the one that owns the repository, not a linked worktree
if [ "$folder" = gush-ios ] && [ "$(git rev-parse --absolute-git-dir)" = "$(cd "$(git rev-parse --git-common-dir)" && pwd -P)" ]; then
  name=main
  remote_dir=code2/gush-ios
  remote_cache='$HOME/Library/Caches/gush-ios-build'
else
  name=$(printf '%s' "$folder" | tr -c 'A-Za-z0-9._-' '-')-$(printf '%s' "$root" | shasum | cut -c1-6)
  remote_dir=code2/gush-ios-$name
  remote_cache="\$HOME/Library/Caches/gush-ios-build-$name"
fi
owner="$name ($(hostname -s):$root)"

case "${AIR_DEVICE:-iphone}" in
  iphone) device=E2F427B2-696F-411A-ABDC-D1A56BABFB38 ;;
  duo) device=F454C1CD-3312-452B-B618-955F63E09406 ;;
  *) device=$AIR_DEVICE ;;
esac
display_flag=""
if [ "$device" = F454C1CD-3312-452B-B618-955F63E09406 ]; then
  display_flag="--display=${AIR_DISPLAY:-1}"
fi

RSYNC_EXCLUDES=(--exclude build/ --exclude .git/ --exclude .DS_Store --exclude xcuserdata/
  --exclude .build/ --exclude __pycache__/ --exclude Experiments/StickerLab/Results/
  --exclude .swiftpm/ --exclude project.xcworkspace/)

# Shell functions shared by every remote command. The lock is a directory, so
# creating it either succeeds for one caller or fails for everyone else. A running
# command touches it every minute; a lock untouched for 30 minutes counts as
# abandoned. Only an explicit `lock` session lets this worktree's commands share it.
remote_prelude() {
  cat <<PRELUDE
set -euo pipefail
owner=$(printf '%q' "$owner")
device=$device
dir="\$HOME/$remote_dir"
cache="$remote_cache"
wait_minutes=${AIR_WAIT:-20}
PRELUDE
  cat <<'PRELUDE'
lock="$HOME/.gush-air-lock"
reclaim="$HOME/.gush-air-lock.reclaim"
acquired=0
beat=""
holder() { cat "$lock/owner" 2>/dev/null || echo unknown; }
stale() { [ -n "$(find "$lock" -maxdepth 1 -name owner -mmin +30 2>/dev/null)" ]; }
# keeps the lock fresh however long a build or test runs, and stops once this shell is gone
heartbeat() {
  ( while sleep 60 && kill -0 $$ 2>/dev/null; do touch "$lock/owner" 2>/dev/null || exit 0; done ) \
    </dev/null >/dev/null 2>&1 &
  beat=$!
}
acquire() {
  local waited=0
  while true; do
    if mkdir "$lock" 2>/dev/null; then
      printf '%s\n' "$owner" > "$lock/owner"; acquired=1; heartbeat; return
    fi
    if [ "$(holder)" = "$owner" ] && [ -e "$lock/session" ]; then touch "$lock/owner"; heartbeat; return; fi
    # One waiter at a time clears an abandoned lock, and checks again first, so it can't
    # remove a lock another waiter has just taken. A reclaim left behind by a killed
    # waiter expires after a minute.
    [ -n "$(find "$reclaim" -maxdepth 0 -mmin +1 2>/dev/null)" ] && rmdir "$reclaim" 2>/dev/null
    if stale && mkdir "$reclaim" 2>/dev/null; then
      if stale; then
        echo "Lock held by $(holder) looks abandoned (30+ min untouched). Taking it." >&2
        rm -rf "$lock"
      fi
      rmdir "$reclaim"; continue
    fi
    if [ "$waited" -ge $((wait_minutes * 60)) ]; then
      echo "Gave up after $wait_minutes min waiting for the Air. Held by: $(holder)" >&2; exit 75
    fi
    [ $((waited % 60)) -eq 0 ] && echo "Air busy, held by: $(holder). Waiting..." >&2
    sleep 5; waited=$((waited + 5))
  done
}
release() {
  if [ -n "$beat" ]; then kill "$beat" 2>/dev/null || true; fi
  if [ "$acquired" = 1 ] && [ "$(holder)" = "$owner" ]; then rm -rf "$lock"; fi
}
trap release EXIT
trap 'exit 130' INT HUP TERM
booted() { xcrun simctl list devices booted | grep -q "$device" || { echo "Simulator $device isn't booted on the Air. Check it before going on." >&2; exit 1; }; }
build() {
  xcodebuild -project Gush.xcodeproj -scheme Gush -configuration Debug \
    -destination "platform=iOS Simulator,id=$device" -derivedDataPath "$cache" -quiet build
}
launch() {
  xcrun simctl install "$device" "$cache/Build/Products/Debug-iphonesimulator/Gush.app"
  xcrun simctl launch --terminate-running-process "$device" dev.pipper.gush -screen "$@" >/dev/null
  sleep 5  # let the first screen settle before anyone captures it
  echo "Launched $1 on $device from $dir"
}
PRELUDE
}

on_air() { { remote_prelude; cat; } | "${SSH[@]}" "$AIR" 'bash -s'; }

sync_checkout() {
  "${SSH[@]}" "$AIR" "mkdir -p $remote_dir"
  rsync -az --checksum --delete -e "${SSH[*]}" "${RSYNC_EXCLUDES[@]}" ./ "${AIR}:${remote_dir}/"
  echo "Synced $root to ${AIR}:${remote_dir}"
}

cmd=${1:-help}
shift || true
case "$cmd" in
  status)
    echo "This worktree: $name -> ~/$remote_dir"
    on_air <<'REMOTE'
trap - EXIT
if [ -d "$lock" ]; then echo "Lock held by: $(holder)"; else echo "Lock: free"; fi
xcrun simctl list devices booted | grep -E '\(Booted\)' || echo "No simulators booted."
REMOTE
    ;;
  sync) sync_checkout ;;
  verify)
    if changes=$(rsync -azn --checksum --delete -i -e "${SSH[*]}" "${RSYNC_EXCLUDES[@]}" ./ "${AIR}:${remote_dir}/"); then
      printf '%s\n' "$changes" | grep -v -e '^\.d' -e '^$' || echo "The Air matches this checkout."
    else
      echo "rsync failed, so nothing was compared." >&2; exit 1
    fi
    ;;
  run)
    screen=${1:-home}; shift || true
    app_args=""; for a in "$@"; do app_args+=" $(printf '%q' "$a")"; done
    sync_checkout
    on_air <<REMOTE
acquire; booted; cd "\$dir"
build
launch $(printf '%q' "$screen")$app_args
REMOTE
    ;;
  launch)
    screen=${1:-home}; shift || true
    app_args=""; for a in "$@"; do app_args+=" $(printf '%q' "$a")"; done
    on_air <<REMOTE
acquire; booted; cd "\$dir"
launch $(printf '%q' "$screen")$app_args
REMOTE
    ;;
  screenshot)
    out=${1:-/tmp/gush-air-$name.png}
    # its own file on the Air, so another capture can't replace it before it's copied
    shot="/tmp/gush-$name-$$-$RANDOM.png"
    on_air <<REMOTE
acquire; booted
if ! log=\$(xcrun simctl io "\$device" screenshot --mask=black $display_flag $shot 2>&1); then
  printf '%s\n' "\$log" >&2; rm -f $shot; exit 1
fi
printf '%s\n' "\$log" | grep -iv -e "detected file type" -e "no display specified" -e "wrote screenshot" || true
REMOTE
    copied=0
    scp -q -o BatchMode=yes "${AIR}:${shot}" "$out" && copied=1
    "${SSH[@]}" "$AIR" "rm -f $shot" || true
    [ "$copied" = 1 ] || { echo "Couldn't copy the screenshot from the Air." >&2; exit 1; }
    echo "Saved $out"
    ;;
  test)
    args=""
    for a in "$@"; do args+=" $(printf '%q' "$a")"; done
    sync_checkout
    on_air <<REMOTE
acquire; booted; cd "\$dir"
xcodebuild -project Gush.xcodeproj -scheme Gush -configuration Debug \
  -destination "platform=iOS Simulator,id=\$device" -derivedDataPath "\$cache" -quiet test$args
REMOTE
    ;;
  lock)
    on_air <<'REMOTE'
acquire; acquired=0; touch "$lock/session"
echo "Lock held by $owner until Scripts/air.sh unlock (or 30 min idle)."
REMOTE
    ;;
  unlock)
    force=${1:-}
    on_air <<REMOTE
trap - EXIT
if [ ! -d "\$lock" ]; then echo "Lock is already free."
elif [ "\$(holder)" = "\$owner" ] || [ "$force" = --force ]; then rm -rf "\$lock"; echo "Released."
else echo "Held by \$(holder), not this worktree. Use --force only if it's abandoned." >&2; exit 1; fi
REMOTE
    ;;
  exec)
    [ $# -ge 1 ] || { echo "Usage: Scripts/air.sh exec 'command'" >&2; exit 2; }
    on_air <<REMOTE
acquire; cd "\$dir"
$*
REMOTE
    ;;
  clean)
    on_air <<'REMOTE'
trap - EXIT
case "$dir" in */code2/gush-ios-*) ;; *) echo "Refusing to delete the main checkout's folders." >&2; exit 1 ;; esac
rm -rf "$dir" "$cache"
echo "Deleted $dir and $cache"
REMOTE
    ;;
  *)
    awk 'NR > 1 && /^#/ { sub(/^# ?/, ""); print; next } NR > 1 { exit }' "$0"
    [ "$cmd" = help ] || exit 2
    ;;
esac
