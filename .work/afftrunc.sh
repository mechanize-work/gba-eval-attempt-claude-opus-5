#!/bin/bash
# afftrunc.sh <nfill> [x] -- truncation of a 64x64 affine object at index 90
# after <nfill> 8x8 affine fillers, measured on line 152.
cd /task
n=$1; x=${2:-67}
N=$n X=$x python3 - > /tmp/aargs.txt <<'PY'
import os
n=int(os.environ['N']); x=int(os.environ['X'])
out=[]
for i in range(91):
    if i < n: out.append('0x0194,0x0000,0x0000')       # 8x8 affine at y=148
    elif i == 90: out.append('0x0174,0x%04X,0x0000' % (0xD600 | x))
    else: out.append('0x0200,0x0000,0x0000')
print(' '.join(out))
PY
T=/task/.work/tmp/at$$; rm -rf $T; mkdir -p $T/o $T/m
python3 probe/genobj2.py 0x0040 $(cat /tmp/aargs.txt) || exit 1
cp probe/obj2_cfg.s $T/cfg.s
(cd $T && /task/probe/build.sh cfg.s 2>&1|grep -i error)
oracle run $T/cfg.gba 4 --dump-frames $T/o >/dev/null 2>&1
./target/release/harness $T/cfg.gba 4 --dump-frames $T/m >/dev/null
T=$T N=$n X=$x python3 - <<'PY'
import os,sys; sys.path.insert(0,'/task/tools')
from cmp import read_ppm
T=os.environ['T']; x=int(os.environ['X'])
def run(p):
    P=read_ppm(p); y=152
    xs=[i for i in range(x,240) if P[(y*240+i)*3:(y*240+i)*3+3]!=b'\x00\x00\x00']
    if not xs: return '-'
    # continuous run from the start, then any stragglers
    k=xs[0]
    for i in xs:
        if i > k+1: break
        k=i
    return '%d..%d(%d)%s' % (xs[0], k, k-xs[0]+1, '+%d'%(len(xs)-(k-xs[0]+1)) if xs[-1]>k else '')
print('nfill=%-3s oracle %-16s mine %s' % (os.environ['N'], run(T+'/o/frame_00003.ppm'), run(T+'/m/frame_00003.ppm')))
PY
rm -rf $T
