#!/bin/bash
# objbisect.sh <N> -- run pp_obj1d_s0m0 with only sprites 0..N-1 active
cd /task
T=/task/.work/tmp/bi$$
rm -rf $T; mkdir -p $T/o $T/m
python3 - "$1" <<'PY'
import sys
sys.path.insert(0,'/task/probe')
import genppu
cfg=dict(genppu.FEATURES['obj1d_s0m0']); cfg['nobj']=int(sys.argv[1])
genppu.gen('bisect', cfg)
PY
cp probe/pp_bisect.gba $T/r.gba
oracle run $T/r.gba 6 --dump-frames $T/o >/dev/null 2>&1
/task/target/release/harness $T/r.gba 6 --dump-frames $T/m >/dev/null
T=$T python3 - "$1" <<'PY'
import os,sys
T=os.environ['T']
def rd(p):
    d=open(p,'rb').read(); i=d.index(b'255\n')+4; return d[i:]
tot=0
for f in range(6):
    o=rd(T+'/o/frame_%05d.ppm'%f); m=rd(T+'/m/frame_%05d.ppm'%f)
    bad=sum(1 for i in range(0,len(o),3) if o[i:i+3]!=m[i:i+3])
    tot+=bad
print('N=%3s total bad=%d'%(sys.argv[1],tot))
PY
rm -rf $T
