#!/bin/bash
# vofs2.sh <ndelay> -- which line a mid-line BG0VOFS write first shows on
cd /task
T=/task/.work/tmp/vo2$$; rm -rf $T; mkdir -p $T/o $T/m
python3 probe/genrasterv.py "$1" 65 ${2:-8bpp} || exit 1
cp probe/rasterv_cfg.s $T/r.s
(cd $T && bash /task/probe/build.sh r.s >/dev/null 2>&1)
oracle run $T/r.gba 8 --dump-frames $T/o >/dev/null 2>&1
./target/release/harness $T/r.gba 8 --dump-frames $T/m >/dev/null
T=$T N=$1 python3 - <<'PY'
import os
T=os.environ['T']
def rd(p):
    d=open(p,'rb').read(); i=d.index(b'255\n')+4; return d[i:]
def row(P,y): return P[y*240*3:(y+1)*240*3]
def firstdiff(a,b):
    for x in range(240):
        if a[x*3:x*3+3]!=b[x*3:x*3+3]: return x
    return -1
tot=0; det=[]
for f in range(2,8):
    a=rd('%s/o/frame_%05d.ppm'%(T,f)); b=rd('%s/m/frame_%05d.ppm'%(T,f))
    bad=[y for y in range(160) if row(a,y)!=row(b,y)]
    tot+=len(bad)
    if bad: det.append((f,bad[0]))
print('delay=%-4s differing lines over 6 frames: %d %s' % (os.environ['N'], tot, det[:4]))
PY
rm -rf $T
