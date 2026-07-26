#!/bin/bash
# vofs4.sh <ndelay> -- mid-line BG0VOFS write on a real 16-colour background
cd /task
T=/task/.work/tmp/v4$$; rm -rf $T; mkdir -p $T/o $T/m
python3 probe/genraster4.py "$1" || exit 1
cp probe/raster4_cfg.s $T/r.s
(cd $T && bash /task/probe/build.sh r.s >/dev/null 2>&1)
oracle run $T/r.gba 8 --dump-frames $T/o >/dev/null 2>&1
./target/release/harness $T/r.gba 8 --dump-frames $T/m >/dev/null
T=$T N=$1 python3 - <<'PY'
import os
T=os.environ['T']
def rd(p):
    d=open(p,'rb').read(); i=d.index(b'255\n')+4; return d[i:]
def sw(P,y):
    v=[(P[(y*240+x)*3]>>3)|((P[(y*240+x)*3+1]>>3)<<5)|((P[(y*240+x)*3+2]>>3)<<10) for x in range(240)]
    for x in range(1,240):
        if v[x]!=v[0]: return x
    return -1
out=[]
for f in range(2,8):
    o=rd('%s/o/frame_%05d.ppm'%(T,f)); m=rd('%s/m/frame_%05d.ppm'%(T,f))
    out.append('%3d/%3d' % (sw(o,50), sw(m,50)))
print('delay=%-4s oracle/mine switch column: %s' % (os.environ['N'], ' '.join(out)))
PY
rm -rf $T
