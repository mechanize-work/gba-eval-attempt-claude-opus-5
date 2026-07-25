#!/bin/bash
# rassweep.sh -- oracle edge vs our exact write cycle, over a delay sweep
cd /task
for d in $(seq 0 1 12); do
  T=/task/.work/tmp/ras$$; rm -rf $T; mkdir -p $T/o $T/m
  python3 probe/genraster.py $d
  cp probe/raster_cfg.s $T/r.s
  (cd $T && bash /task/probe/build.sh r.s >/dev/null 2>&1)
  oracle run $T/r.gba 8 --dump-frames $T/o >/dev/null 2>&1
  WATCH=4000010 ./target/release/harness $T/r.gba 8 --dump-frames $T/m 2>$T/w.txt >/dev/null
  python3 - $d $T <<'PY'
import sys, re
d=int(sys.argv[1]); T=sys.argv[2]
def rd(p):
    x=open(p,'rb').read(); i=x.index(b'255\n')+4; return x[i:]
def edge(P):
    for x in range(80):
        if P[(50*240+x)*3:(50*240+x)*3+3]!=P[(49*240+x)*3:(49*240+x)*3+3]: return x
    return -1
eo=[edge(rd('%s/o/frame_%05d.ppm'%(T,f))) for f in range(2,8)]
em=[edge(rd('%s/m/frame_%05d.ppm'%(T,f))) for f in range(2,8)]
cyc=[int(m.group(1)) for m in re.finditer(r'vcount=50 ppucyc=(\d+)', open(T+'/w.txt').read())]
print('d=%-3d cyc %s' % (d, cyc[2:8]))
print('      oracle %s  mine %s' % (eo, em))
PY
  rm -rf $T
done
