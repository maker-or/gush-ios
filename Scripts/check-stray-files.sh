#!/usr/bin/env bash
# Refuses commits and pull requests that add files which don't belong in the repo:
# a copy of the project made by a mistyped remote address (e.g. `user@host.localode2/`),
# a second Xcode project, or a large binary. Pass the paths being added, one per line, on stdin.
#   pre-commit:  git diff --cached --name-only --diff-filter=A | Scripts/check-stray-files.sh --staged
#   CI:          git diff --name-only --diff-filter=A base...head | Scripts/check-stray-files.sh
set -uo pipefail
staged=${1:-}
limit=$((5 * 1024 * 1024))
problems=()
while IFS= read -r path; do
  [ -z "$path" ] && continue
  top=${path%%/*}
  if [[ "$path" == */* && ( "$top" == *@* || "$top" == *:* ) ]]; then
    problems+=("$path: folder '$top' looks like a remote address, so something copied the repo into itself")
  elif [[ "$path" == */Gush.xcodeproj/* || "$path" == */MACHINE.md ]]; then
    problems+=("$path: a second copy of the project")
  else
    if [ "$staged" = "--staged" ]; then size=$(git cat-file -s ":$path" 2>/dev/null || echo 0)
    else size=$(wc -c < "$path" 2>/dev/null || echo 0); fi
    if [ "${size:-0}" -gt "$limit" ]; then problems+=("$path: $((size / 1024 / 1024)) MB, over the 5 MB limit"); fi
  fi
done
if [ ${#problems[@]} -gt 0 ]; then
  echo "These files shouldn't be committed:" >&2
  printf '  %s\n' "${problems[@]}" >&2
  echo "Unstage them (git restore --staged <path>) and delete any stray copy. See AGENTS.md." >&2
  exit 1
fi
