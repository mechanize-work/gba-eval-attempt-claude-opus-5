#!/bin/bash
# replay.sh <rom> <frames> [replay] -- compare video and audio while feeding input
cd /task
rom=$1; n=${2:-600}; rp=${3:-replays/generic.txt}
name=$(basename $rom .gba)
T=/task/.work/tmp/rp$$; rm -rf $T; mkdir -p $T/o $T/m
oracle run $rom $n --replay $rp --dump-frames $T/o --dump-audio $T/o.wav >/dev/null 2>&1
./target/release/harness $rom $n --replay $rp --dump-frames $T/m --dump-audio $T/m.wav >/dev/null
printf "%-14s video " $name
python3 tools/cmp.py $T/o $T/m 2>/dev/null | sed -n 2p
printf "%-14s audio " $name
python3 tools/audcmp.py $T/o.wav $T/m.wav 2>/dev/null | sed -n 2p
rm -rf $T
