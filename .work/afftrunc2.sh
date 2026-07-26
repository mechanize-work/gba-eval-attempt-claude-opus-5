#!/bin/bash
# afftrunc2.sh <nfill> <idx> <a0> <a1> -- as afftrunc, with one extra object
# placed at <idx> so its cost shows up in where obj90 gets truncated.
cd /task
n=$1; idx=$2; A0=$3; A1=$4
N=$n I=$idx A0=$A0 A1=$A1 python3 - > /tmp/aargs.txt <<'PY'
import os
n=int(os.environ['N']); idx=int(os.environ['I'])
out=[]
for i in range(91):
    if i == idx: out.append('%s,%s,0x0000' % (os.environ['A0'], os.environ['A1']))
    elif i < n: out.append('0x0194,0x0000,0x0000')
    elif i == 90: out.append('0x0174,0xD643,0x0000')
    else: out.append('0x0200,0x0000,0x0000')
print(' '.join(out))
PY
T=/task/.work/tmp/at$$; rm -rf $T; mkdir -p $T/o $T/m
python3 probe/genobj2.py 0x0040 $(cat /tmp/aargs.txt) || exit 1
cp probe/obj2_cfg.s $T/cfg.s
(cd $T && /task/probe/build.sh cfg.s 2>&1|grep -i error)
oracle run $T/cfg.gba 4 --dump-frames $T/o >/dev/null 2>&1
./target/release/harness $T/cfg.gba 4 --dump-frames $T/m >/dev/null
T=$T N=$n L="$idx:$A0,$A1" python3 - <<'PY'
import os,sys; sys.path.insert(0,'/task/tools')
from cmp import read_ppm
T=os.environ['T']
def run(p):
    P=read_ppm(p); y=152
    xs=[i for i in range(67,240) if P[(y*240+i)*3:(y*240+i)*3+3]!=b'\x00\x00\x00']
    if not xs: return 0
    k=xs[0]
    for i in xs:
        if i > k+1: break
        k=i
    return k-xs[0]+1
a=run(T+'/o/frame_00003.ppm'); b=run(T+'/m/frame_00003.ppm')
print('nfill=%-3s %-22s oracle %2d  mine %2d  %s' % (os.environ['N'], os.environ['L'], a, b, '' if a==b else 'DIFF %+d' % (2*(a-b))))
PY
rm -rf $T
