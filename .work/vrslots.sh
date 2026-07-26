#!/bin/bash
# vrslots.sh <mode> <dispcnt_extra> [op] [line] [lo] [hi] [base]
# Map the PPU's VRAM slots: for each access cycle, did the oracle stall?
cd /task
mode=$1; extra=$2; op=${3:-strh}; line=${4:-60}; lo=${5:-0}; hi=${6:-35}; base=${7:-5}
bgcnt=${8:-0}; nobj=${9:-0}
T=/task/.work/tmp/vs$$; rm -rf $T; mkdir -p $T/o
for off in $(seq $lo $hi); do
  python3 probe/genvram.py $mode $op $extra $line $off 15 32 $bgcnt $nobj || exit 1
  cp probe/vram_cfg.s $T/cfg.s
  (cd $T && /task/probe/build.sh cfg.s >/dev/null 2>&1)
  oracle run $T/cfg.gba 4 --dump-frames $T/o >/dev/null 2>&1
  v=$(python3 probe/read.py $T/o/frame_00003.ppm 1 | head -1 | awk '{print $3}')
  c=$(WATCH=6000000 ./target/release/harness $T/cfg.gba 4 2>&1 >/dev/null | grep '^VC' | head -1 | sed 's/VC c=//;s/ .*//')
  echo "$c $(( (v >> 16) - base ))"
done
rm -rf $T
