#!/bin/bash
# run.sh <probe.gba> <frames> <rows> [framelist]
cd /task
rom=$1; n=$2; rows=${3:-8}
rm -rf /tmp/po /tmp/pm; mkdir -p /tmp/po /tmp/pm
oracle run $rom $n --dump-frames /tmp/po >/dev/null 2>&1
./target/release/harness $rom $n --dump-frames /tmp/pm >/dev/null
for f in ${4:-$((n-1))}; do
  printf "== frame %d ==\n" $f
  paste <(python3 probe/read.py $(printf "/tmp/po/frame_%05d.ppm" $f) $rows) \
        <(python3 probe/read.py $(printf "/tmp/pm/frame_%05d.ppm" $f) $rows | awk '{print $2}')
done
