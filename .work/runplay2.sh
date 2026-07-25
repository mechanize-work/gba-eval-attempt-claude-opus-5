#!/bin/bash
cd /task
for rom in "$@"; do
  echo "=== $rom"
  python3 tools/play.py dev-roms/$rom.gba /task/.work/keys1.txt --checkpoints 700,1000 --out /tmp/pl_$rom 2>&1 | tail -4
done
