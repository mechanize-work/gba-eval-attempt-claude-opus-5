#!/bin/bash
# rastest.sh <ndelay> -- edge position of a mid-line BG0HOFS write, oracle vs ours
cd /task
T=/task/.work/tmp/ras$$; rm -rf $T; mkdir -p $T/o $T/m
python3 probe/genraster.py "$1" || exit 1
cp probe/raster_cfg.s $T/r.s
(cd $T && bash /task/probe/build.sh r.s >/dev/null 2>&1)
oracle run $T/r.gba 8 --dump-frames $T/o >/dev/null 2>&1
./target/release/harness $T/r.gba 8 --dump-frames $T/m >/dev/null
python3 - "$1" $T <<'PY'
import sys
n=int(sys.argv[1]); T=sys.argv[2]
def rd(p):
    d=open(p,'rb').read(); i=d.index(b'255\n')+4; return d[i:]
def edge(P):
    for x in range(60):
        a=P[(50*240+x)*3:(50*240+x)*3+3]; b=P[(49*240+x)*3:(49*240+x)*3+3]
        if a!=b: return x
    return -1
eo=[edge(rd('%s/o/frame_%05d.ppm'%(T,f))) for f in range(2,8)]
em=[edge(rd('%s/m/frame_%05d.ppm'%(T,f))) for f in range(2,8)]
print('delay=%-4d oracle %s   mine %s' % (n, eo, em))
PY
rm -rf $T
