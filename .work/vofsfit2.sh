#!/bin/bash
# vofsfit2.sh <delay...> -- per frame: our write position and the column the
# reference and we first show the new vertical scroll at
cd /task
T=/task/.work/tmp/vg$$; rm -rf $T; mkdir -p $T/o $T/m
for n in "$@"; do
  python3 probe/genrasterv.py $n || exit 1
  cp probe/rasterv_cfg.s $T/r.s
  (cd $T && bash /task/probe/build.sh r.s >/dev/null 2>&1)
  oracle run $T/r.gba 8 --dump-frames $T/o >/dev/null 2>&1
  ./target/release/harness $T/r.gba 8 --dump-frames $T/m >/dev/null
  W=$(IOLOG=1,0 ./target/release/harness $T/r.gba 8 2>&1 >/dev/null | awk '/v=41/ {print $5}' | sed 's/ppu_cyc=//' | paste -sd,)
  T=$T N=$n W="$W" python3 - <<'PY'
import os
T=os.environ['T']
def rd(p):
    d=open(p,'rb').read(); i=d.index(b'255\n')+4; return d[i:]
def switch(P, y):
    v=[(P[(y*240+x)*3]>>3) | ((P[(y*240+x)*3+1]>>3)<<5) | ((P[(y*240+x)*3+2]>>3)<<10) for x in range(240)]
    for x in range(1,240):
        if v[x]-v[x-1] != 1: return x
    return -1
w=[int(x) for x in os.environ['W'].split(',') if x]
out=[]
for f in range(2,8):
    o=rd('%s/o/frame_%05d.ppm'%(T,f)); m=rd('%s/m/frame_%05d.ppm'%(T,f))
    cyc = w[f-2] if f-2 < len(w) else -1
    out.append('c=%3d o=%3d m=%3d' % (cyc, switch(o,50), switch(m,50)))
print('delay=%-4s %s' % (os.environ['N'], '  '.join(out)))
PY
done
rm -rf $T
