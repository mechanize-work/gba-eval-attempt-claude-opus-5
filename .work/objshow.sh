#!/bin/bash
# objshow.sh <dispcnt_extra> <a0,a1,a2> ... -- bounding box of what each emulator draws
cd /task
T=/task/.work/tmp/os$$; rm -rf $T; mkdir -p $T/o $T/m
python3 probe/genobj2.py "$@" || exit 1
cp probe/obj2_cfg.s $T/cfg.s
(cd $T && /task/probe/build.sh cfg.s 2>&1 | grep -i error)
oracle run $T/cfg.gba 4 --dump-frames $T/o >/dev/null 2>&1
./target/release/harness $T/cfg.gba 4 --dump-frames $T/m >/dev/null
T=$T python3 - <<'PY'
import os, sys
sys.path.insert(0,'/task/tools')
from cmp import read_ppm
T=os.environ['T']
for tag, f in (('oracle', T+'/o/frame_00003.ppm'), ('mine', T+'/m/frame_00003.ppm')):
    P=read_ppm(f)
    px=[(i//3%240, i//3//240) for i in range(0,len(P),3) if P[i:i+3]!=b'\x00\x00\x00']
    if not px:
        print('%-7s nothing drawn' % tag); continue
    xs=[p[0] for p in px]; ys=[p[1] for p in px]
    print('%-7s n=%4d  x %d..%d  y %d..%d' % (tag, len(px), min(xs), max(xs), min(ys), max(ys)))
PY
rm -rf $T
