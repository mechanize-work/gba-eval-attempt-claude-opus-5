#!/bin/bash
# objrand.sh <mark_y> <args...>  -- marker row for an explicit/random filler set
cd /task
T=/task/.work/tmp/pr$$
rm -rf $T; mkdir -p $T/o $T/m
python3 probe/genobjrand.py "$@" || exit 1
cp probe/objrand_cfg.s $T/cfg.s
(cd $T && /task/probe/build.sh cfg.s 2>&1 | grep -i error)
oracle run $T/cfg.gba 4 --dump-frames $T/o >/dev/null 2>&1
/task/target/release/harness $T/cfg.gba 4 --dump-frames $T/m >/dev/null
MARKY=$1 T=$T python3 - <<'PY'
import os
T=os.environ['T']; y=int(os.environ['MARKY'],0)+2
def rd(p):
    d=open(p,'rb').read(); i=d.index(b'255\n')+4; return d[i:]
o=rd(T+'/o/frame_00003.ppm'); m=rd(T+'/m/frame_00003.ppm')
a=[1 if o[((y*240)+k*8)*3]>0x40 else 0 for k in range(30)]
b=[1 if m[((y*240)+k*8)*3]>0x40 else 0 for k in range(30)]
print('oracle=%2d mine=%2d %s' % (sum(a), sum(b), 'ok' if a==b else 'DIFF'))
if a!=b:
    print('  oracle', ''.join(map(str,a)))
    print('  mine  ', ''.join(map(str,b)))
PY
rm -rf $T
