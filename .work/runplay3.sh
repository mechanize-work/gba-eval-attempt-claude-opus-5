#!/bin/bash
cd /task
for rom in "$@"; do
  echo "=== $rom"
  timeout 900 python3 tools/play.py dev-roms/$rom.gba /task/.work/keys2.txt --checkpoints 430 --out /tmp/pl_$rom 2>&1 | tail -3
done
