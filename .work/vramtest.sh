#!/bin/bash
# vramtest.sh <mode> <op> [dispcnt_extra] -- access cost across 32 line positions
cd /task
T=/task/.work/tmp/vr$$; rm -rf $T; mkdir -p $T/o $T/m
python3 probe/genvram.py "$@" || exit 1
cp probe/vram_cfg.s $T/cfg.s
(cd $T && /task/probe/build.sh cfg.s 2>&1 | grep -i error)
oracle run $T/cfg.gba 40 --dump-frames $T/o >/dev/null 2>&1
./target/release/harness $T/cfg.gba 40 --dump-frames $T/m >/dev/null
o=$(python3 probe/read.py $T/o/frame_00039.ppm 32 | awk '{printf "%s ", $2}')
m=$(python3 probe/read.py $T/m/frame_00039.ppm 32 | awk '{printf "%s ", $2}')
echo "mode=$1 op=$2"
echo "  oracle $o"
echo "  mine   $m"
rm -rf $T
