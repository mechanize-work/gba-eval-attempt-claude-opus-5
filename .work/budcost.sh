#!/bin/bash
# budcost.sh <a0,a1,a2> [nfill] -- cost of one object, read off the truncation
# of a 64x64 affine test object drawn after it on line 44.
cd /task
extra=$1; n=${2:-30}
args=""
for i in $(seq 1 $n); do args="$args 0x0128,0x0000,0x0C00"; done
[ -n "$extra" ] && args="$args $extra"
args="$args 0x0128,0xC064,0x0000"
T=/task/.work/tmp/bq$$; rm -rf $T; mkdir -p $T/o $T/m
python3 probe/genobj2.py 0 $args || exit 1
cp probe/obj2_cfg.s $T/cfg.s
(cd $T && /task/probe/build.sh cfg.s 2>&1 | grep -i error)
oracle run $T/cfg.gba 4 --dump-frames $T/o >/dev/null 2>&1
./target/release/harness $T/cfg.gba 4 --dump-frames $T/m >/dev/null
T=$T E="$extra" python3 - <<'PY'
import os, sys
sys.path.insert(0,'/task/tools')
from cmp import read_ppm
T=os.environ['T']
def extent(P, y=44):
    xs=[x for x in range(100,164) if P[(y*240+x)*3:(y*240+x)*3+3]!=b'\x00\x00\x00']
    return len(xs)
a=extent(read_ppm(T+'/o/frame_00003.ppm')); b=extent(read_ppm(T+'/m/frame_00003.ppm'))
print('%-24s oracle %2d  mine %2d %s' % (os.environ['E'] or '(none)', a, b, '' if a==b else 'DIFF'))
PY
rm -rf $T
