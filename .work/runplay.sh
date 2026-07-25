#!/bin/bash
cd /task
for rom in anguna trogdor xniq meteorain another-world; do
  echo "=== $rom"
  python3 tools/play.py dev-roms/$rom.gba /task/.work/mash.txt --checkpoints 500,800,1100,1400 --out /tmp/play_$rom 2>&1 | tail -6
done
