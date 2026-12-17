#!/bin/bash
set -eu
cd "$(dirname "$0")"
mkdir -p build
python3 generate.py
for ((i=0;i<360;i++)); do
  printf 'screenshot %s/build/%03d.png\nadvance 1\n' "$PWD" "$i"
done | ~/.rive/bin/rive . --commands >build/render.log 2>&1
ffmpeg -loglevel error -y -framerate 60 -i build/%03d.png -frames:v 360 -pix_fmt yuv420p -crf 17 -movflags faststart build/StickerPress.mp4
