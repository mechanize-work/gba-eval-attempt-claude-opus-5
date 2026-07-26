#!/bin/bash
# vrmap.sh <mode> <op> <extra> <line> <pad> <off_lo> <off_hi> [base_cost]
# For each offset: our access cycle c for the first sample, and whether the
# oracle stalled on it.
cd /task
mode=$1; op=$2; extra=$3; line=$4; pad=$5; lo=$6; hi=$7; base=${8:-5}
T=/task/.work/tmp/vm$$; rm -rf $T; mkdir -p $T/o
for off in $(seq $lo $hi); do
  python3 probe/genvram.py $mode $op $extra $line $off $pad || exit 1
  cp probe/vram_cfg.s $T/cfg.s
  (cd $T && /task/probe/build.sh cfg.s >/dev/null 2>&1)
  oracle run $T/cfg.gba 4 --dump-frames $T/o >/dev/null 2>&1
  ocost=$(python3 probe/read.py $T/o/frame_00003.ppm 1 | head -1 | awk '{print $3}')
  ostall=$(( ($ocost >> 16) - base ))
  c=$(WATCH=6000000 ./target/release/harness $T/cfg.gba 4 2>&1 >/dev/null | grep '^VC' | head -1 | sed 's/VC c=//;s/ .*//')
  rm -rf $T/m; mkdir -p $T/m
  ./target/release/harness $T/cfg.gba 4 --dump-frames $T/m >/dev/null 2>&1
  mcost=$(python3 probe/read.py $T/m/frame_00003.ppm 1 | head -1 | awk '{print $3}')
  mstall=$(( ($mcost >> 16) - base ))
  echo "off=$off c=$c ostall=$ostall mstall=$mstall"
done
rm -rf $T
