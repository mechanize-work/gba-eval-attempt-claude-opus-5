#!/bin/bash
# affrot.sh <a0> <a1> [aff params] -- rows a lone double-size affine object covers
cd /task
a0=$1; a1=$2; aff=${3:-aff=0,0x100,0,0,0x100}
T=/task/.work/tmp/ar$$; rm -rf $T; mkdir -p $T/o $T/m
python3 probe/genobj2.py 0x0040 "$aff" "$a0,$a1,0x0000" || exit 1
cp probe/obj2_cfg.s $T/cfg.s
(cd $T && /task/probe/build.sh cfg.s 2>&1|grep -i error)
oracle run $T/cfg.gba 4 --dump-frames $T/o >/dev/null 2>&1
./target/release/harness $T/cfg.gba 4 --dump-frames $T/m >/dev/null
T=$T L="$a0,$a1 $aff" python3 - <<'PY'
import os,sys; sys.path.insert(0,'/task/tools')
from cmp import read_ppm
T=os.environ['T']
def rows(p):
    P=read_ppm(p)
    out=[]
    for y in range(160):
        n=sum(1 for x in range(240) if P[(y*240+x)*3:(y*240+x)*3+3]!=b'\x00\x00\x00')
        if n: out.append((y,n))
    return out
a=rows(T+'/o/frame_00003.ppm'); b=rows(T+'/m/frame_00003.ppm')
print(os.environ['L'])
print('  oracle rows', a[:4], '...', a[-3:], 'count', len(a))
print('  mine   rows', b[:4], '...', b[-3:], 'count', len(b))
PY
rm -rf $T
