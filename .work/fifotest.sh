#!/bin/bash
# fifotest.sh <period> -- when the reference refills a sound FIFO
cd /task
T=/task/.work/tmp/ff$$; rm -rf $T; mkdir -p $T/o $T/m
python3 probe/genfifo.py "$@" || exit 1
cp probe/fifo_cfg.s $T/cfg.s
(cd $T && /task/probe/build.sh cfg.s 2>&1 | grep -i error)
oracle run $T/cfg.gba 20 --dump-frames $T/o >/dev/null 2>&1
./target/release/harness $T/cfg.gba 20 --dump-frames $T/m >/dev/null
for w in o m; do
  printf "  %s " $w
  python3 probe/read.py $T/$w/frame_00019.ppm 32 | awk '{printf "%s ", $2}'
  echo
done
rm -rf $T
