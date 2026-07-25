#!/bin/bash
cd /task
T=/task/.work/tmp/kt$$; rm -rf $T; mkdir -p $T/o $T/m
python3 probe/genkeys.py "$1" "$2" || exit 1
cp probe/keys_cfg.s $T/cfg.s
(cd $T && /task/probe/build.sh cfg.s 2>&1 | grep -i error)
oracle run $T/cfg.gba 80 --replay "$3" --dump-frames $T/o >/dev/null 2>&1
./target/release/harness $T/cfg.gba 80 --replay "$3" --dump-frames $T/m >/dev/null
for w in o m; do
  python3 probe/read.py $T/$w/frame_00079.ppm 64 | awk '{printf "%s ", $3}' | python3 -c "
import sys
vals=sys.stdin.read().split()
idx=[i for i,v in enumerate(vals) if v!='0x000003FF']
print('$w pressed on samples', idx[0] if idx else None, '..', idx[-1] if idx else None)
"
done
rm -rf $T
