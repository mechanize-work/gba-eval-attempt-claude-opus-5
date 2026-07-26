#!/bin/bash
# vofsfit.sh <delay...> -- write position (ppucyc) against the column the
# reference first shows the new vertical scroll at, per frame
cd /task
T=/task/.work/tmp/vf$$; rm -rf $T; mkdir -p $T/o $T/m
for n in "$@"; do
  python3 probe/genrasterv.py $n || exit 1
  cp probe/rasterv_cfg.s $T/r.s
  (cd $T && bash /task/probe/build.sh r.s >/dev/null 2>&1)
  oracle run $T/r.gba 8 --dump-frames $T/o >/dev/null 2>&1
  ./target/release/harness $T/r.gba 8 --dump-frames $T/m >/dev/null
  W=$(WATCH=4000012 ./target/release/harness $T/r.gba 8 2>&1 >/dev/null | awk '/val=0041/ {print $2"/"$3}' | sed 's/vcount=//;s/ppucyc=//' | paste -sd' ')
  T=$T N=$n W="$W" python3 - <<'PY'
import os
T=os.environ['T']
def rd(p):
    d=open(p,'rb').read(); i=d.index(b'255\n')+4; return d[i:]
def row(P,y): return P[y*240*3:(y+1)*240*3]
def switch(P, y):
    # the colour ramp steps by one a pixel; the first break is where the
    # scroll changed
    a=row(P,y)
    v=[(a[x*3]>>3) | ((a[x*3+1]>>3)<<5) | ((a[x*3+2]>>3)<<10) for x in range(240)]
    for x in range(1,240):
        if (v[x]-v[x-1]) != 1: return x
    return -1
o=rd('%s/o/frame_00007.ppm'%T); m=rd('%s/m/frame_00007.ppm'%T)
print('delay=%-4s writes=%s  oracle sw50=%3d sw51=%3d  mine sw50=%3d sw51=%3d' %
      (os.environ['N'], os.environ['W'], switch(o,50), switch(o,51), switch(m,50), switch(m,51)))
PY
done
rm -rf $T
