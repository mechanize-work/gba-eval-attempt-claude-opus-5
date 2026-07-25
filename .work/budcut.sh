#!/bin/bash
# budcut.sh <nfill> [affine_test] -- how a budget cut truncates the last object
# Fillers: 8x8 affine sprites at (0, line 40); test object: 64x64 at x=100.
cd /task
n=$1; afftest=${2:-0}
args=""
for i in $(seq 1 $n); do args="$args 0x0128,0x0000,0x0C00"; done
if [ "$afftest" = 1 ]; then t0=0x0128; else t0=0x0028; fi
args="$args $t0,0xC064,0x0000"
T=/task/.work/tmp/bc$$; rm -rf $T; mkdir -p $T/o $T/m
python3 probe/genobj2.py 0 $args || exit 1
cp probe/obj2_cfg.s $T/cfg.s
(cd $T && /task/probe/build.sh cfg.s 2>&1 | grep -i error)
oracle run $T/cfg.gba 4 --dump-frames $T/o >/dev/null 2>&1
./target/release/harness $T/cfg.gba 4 --dump-frames $T/m >/dev/null
T=$T N=$n python3 - <<'PY'
import os, sys
sys.path.insert(0,'/task/tools')
from cmp import read_ppm
T=os.environ['T']
A=read_ppm(T+'/o/frame_00003.ppm'); B=read_ppm(T+'/m/frame_00003.ppm')
def extent(P, y=44):
    xs=[x for x in range(100,164) if P[(y*240+x)*3:(y*240+x)*3+3]!=b'\x00\x00\x00']
    return (xs[0], xs[-1], len(xs)) if xs else None
print('nfill=%-3s oracle test-object pixels %s   mine %s' % (os.environ['N'], extent(A), extent(B)))
PY
rm -rf $T
