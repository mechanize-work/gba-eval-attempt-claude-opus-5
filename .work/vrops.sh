#!/bin/bash
# vrops.sh -- oracle cost of each access pattern in IWRAM (no contention) and
# VRAM (contended), for four consecutive phases
cd /task
T=/task/.work/tmp/vo$$; rm -rf $T; mkdir -p $T/o
for op in "$@"; do
  line="$op:"
  for r in iw vr; do
    line="$line  $r"
    for off in 0 1 2 3; do
      python3 probe/genvram.py 3 ${op}_$r 0 60 $off 15 || exit 1
      cp probe/vram_cfg.s $T/cfg.s
      (cd $T && /task/probe/build.sh cfg.s>/dev/null 2>&1)
      oracle run $T/cfg.gba 4 --dump-frames $T/o >/dev/null 2>&1
      v=$(python3 probe/read.py $T/o/frame_00003.ppm 1|head -1|awk '{print $3}')
      line="$line $(( v >> 16 ))"
    done
  done
  echo "$line"
done
rm -rf $T
