#!/bin/bash
# keytest.sh <line> <replay> -- which frame a key press becomes visible on
cd /task
T=/task/.work/tmp/kt$$; rm -rf $T; mkdir -p $T/o $T/m
python3 probe/genkeys.py "$1" || exit 1
cp probe/keys_cfg.s $T/cfg.s
(cd $T && /task/probe/build.sh cfg.s 2>&1 | grep -i error)
oracle run $T/cfg.gba 80 --replay "$2" --dump-frames $T/o >/dev/null 2>&1
./target/release/harness $T/cfg.gba 80 --replay "$2" --dump-frames $T/m >/dev/null
for w in o m; do
  python3 probe/read.py $T/$w/frame_00079.ppm 64 | awk '{printf "%s ", $3}' | sed "s/^/  $w /"
  echo
done
rm -rf $T
