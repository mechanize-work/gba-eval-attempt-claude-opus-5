#!/bin/bash
# vofstest.sh <ndelay> [reg] -- does a mid-line scroll write show on this line?
cd /task
reg=${2:-0x12}
T=/task/.work/tmp/vo$$; rm -rf $T; mkdir -p $T/o $T/m
python3 probe/genraster.py "$1" $reg 64 || exit 1
cp probe/raster_cfg.s $T/r.s
(cd $T && bash /task/probe/build.sh r.s >/dev/null 2>&1)
oracle run $T/r.gba 8 --dump-frames $T/o >/dev/null 2>&1
./target/release/harness $T/r.gba 8 --dump-frames $T/m >/dev/null
T=$T N=$1 R=$reg python3 - <<'PY'
import os
T=os.environ['T']
def rd(p):
    d=open(p,'rb').read(); i=d.index(b'255\n')+4; return d[i:]
def row(P,y): return P[y*240*3:(y+1)*240*3]
def firstdiff(P,y1,y2):
    a,b=row(P,y1),row(P,y2)
    for x in range(240):
        if a[x*3:x*3+3]!=b[x*3:x*3+3]: return x
    return -1
for tag in ('o','m'):
    P=rd('%s/%s/frame_00007.ppm'%(T,tag))
    print('%s delay=%-4s reg=%s  line50 vs 49 first diff %3d   line51 vs 49 %3d' %
          (tag, os.environ['N'], os.environ['R'], firstdiff(P,50,49), firstdiff(P,51,49)))
PY
rm -rf $T
