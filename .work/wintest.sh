#!/bin/bash
# wintest.sh <w1h> [w1v] -- extent of window 1 shown by a full-width object
cd /task
w1h=$1; w1v=${2:-0x00A0}
T=/task/.work/tmp/w$$; rm -rf $T; mkdir -p $T/o $T/m
python3 probe/genobj2.py 0x4000 win=0x1000,0x0000 winh=0,$w1h winv=0,$w1v \
  0x2028,0xC000,0x0000 0x2028,0xC040,0x0000 0x2028,0xC080,0x0000 0x2028,0xC0C0,0x0000 || exit 1
cp probe/obj2_cfg.s $T/cfg.s
(cd $T && /task/probe/build.sh cfg.s 2>&1 | grep -i error)
oracle run $T/cfg.gba 4 --dump-frames $T/o >/dev/null 2>&1
./target/release/harness $T/cfg.gba 4 --dump-frames $T/m >/dev/null
T=$T W=$w1h python3 - <<'PY'
import os, sys
sys.path.insert(0,'/task/tools')
from cmp import read_ppm
T=os.environ['T']
def span(P, y=60):
    xs=[x for x in range(240) if P[(y*240+x)*3:(y*240+x)*3+3]!=b'\x00\x00\x00']
    if not xs: return 'none'
    runs=[]; s=xs[0]; p=xs[0]
    for x in xs[1:]:
        if x!=p+1: runs.append((s,p)); s=x
        p=x
    runs.append((s,p))
    return runs
A=read_ppm(T+'/o/frame_00003.ppm'); B=read_ppm(T+'/m/frame_00003.ppm')
print('%-8s oracle %-24s mine %s %s' % (os.environ['W'], span(A), span(B), 'ok' if span(A)==span(B) else 'DIFF'))
PY
rm -rf $T
