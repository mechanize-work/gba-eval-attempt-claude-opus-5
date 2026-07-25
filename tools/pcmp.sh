#!/bin/bash
# pcmp.sh <rom.gba> [frames]  -- compare against the oracle, caching oracle output
cd /task
rom=$1
n=${2:-30}
name=$(basename $rom .gba)
cache=/task/.work/ocache/${name}_$n
if [ ! -f "$cache/frame_00000.ppm" ]; then
  mkdir -p "$cache"
  oracle run $rom $n --dump-frames "$cache" >/dev/null 2>&1
fi
out=/tmp/pcmp_$name
rm -rf $out; mkdir -p $out
./target/release/harness $rom $n --dump-frames $out >/dev/null 2>&1
printf "%-16s " $name
python3 tools/cmp.py "$cache" $out 2>/dev/null | sed -n 2p
