#!/bin/bash
# obj2.sh <dispcnt_extra> <a0,a1,a2> ... -- compare an explicit object set
cd /task
T=/task/.work/tmp/o2_$$
rm -rf $T; mkdir -p $T/o $T/m
python3 probe/genobj2.py "$@" || exit 1
cp probe/obj2_cfg.s $T/cfg.s
(cd $T && /task/probe/build.sh cfg.s 2>&1 | grep -i error)
oracle run $T/cfg.gba 4 --dump-frames $T/o >/dev/null 2>&1
/task/target/release/harness $T/cfg.gba 4 --dump-frames $T/m >/dev/null
T=$T python3 - <<'PY'
import os, sys
sys.path.insert(0,'/task/tools')
from cmp import read_ppm
T=os.environ['T']
A=read_ppm(T+'/o/frame_00003.ppm'); B=read_ppm(T+'/m/frame_00003.ppm')
bad=[(i//3%240, i//3//240) for i in range(0,len(A),3) if A[i:i+3]!=B[i:i+3]]
print('mismatched pixels:', len(bad))
if bad:
    rows={}
    for x,y in bad: rows.setdefault(y,[]).append(x)
    for y in sorted(rows)[:6]:
        xs=rows[y]
        i=(y*240+xs[0])*3
        print('  y=%3d n=%3d x=%s..%s  first: oracle=%s mine=%s' %
              (y, len(xs), xs[0], xs[-1], tuple(v>>3 for v in A[i:i+3]), tuple(v>>3 for v in B[i:i+3])))
PY
rm -rf $T
