#!/bin/bash
# scmp.sh <probe.s> [frames] [n] -- build a static probe and compare its recorded words
cd /task
src=$1; n=${2:-8}; cnt=${3:-32}
b=$(basename $src .s)
T=/task/.work/tmp/sc$$; rm -rf $T; mkdir -p $T/o $T/m
cp probe/$b.s $T/
(cd $T && bash /task/probe/build.sh $b.s 2>&1 | grep -i error)
oracle run $T/$b.gba $n --dump-frames $T/o >/dev/null 2>&1
./target/release/harness $T/$b.gba $n --dump-frames $T/m >/dev/null
paste <(python3 probe/read.py $T/o/frame_$(printf %05d $((n-1))).ppm $cnt) \
      <(python3 probe/read.py $T/m/frame_$(printf %05d $((n-1))).ppm $cnt | awk '{print $3}') |
  awk -v b=$b '{if ($3 != $4) {bad++; if (bad<6) print "  " b " " $1 " oracle=" $3 " mine=" $4}} END {printf "%-14s %d of %d words differ\n", b, bad+0, NR}'
rm -rf $T
