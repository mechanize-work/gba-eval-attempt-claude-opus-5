#!/bin/bash
# probesprite.sh <size> -- put a controlled sprite at index 65 of the pp scene
cd /task
T=/task/.work/tmp/ps$$
rm -rf $T; mkdir -p $T/o $T/m
python3 - "$1" <<'PY'
import sys
sys.path.insert(0,'/task/probe')
import genppu
size=int(sys.argv[1])
cfg=dict(genppu.FEATURES['obj1d_s0m0'])
cfg['nobj']=66
cfg['setobj']=(65, 112 | 0x2000, 100 | (size<<14), 0x0000)
genppu.gen('probespr', cfg)
PY
cp probe/pp_probespr.gba $T/r.gba
oracle run $T/r.gba 6 --dump-frames $T/o >/dev/null 2>&1
/task/target/release/harness $T/r.gba 6 --dump-frames $T/m >/dev/null
T=$T python3 - "$1" <<'PY'
import os,sys
T=os.environ['T']
def rd(p):
    d=open(p,'rb').read(); i=d.index(b'255\n')+4; return d[i:]
o=rd(T+'/o/frame_00004.ppm'); m=rd(T+'/m/frame_00004.ppm')
# is anything drawn at (100..103, 112..115)?  compare against the same pixels in
# the frame where the sprite is off (approximate: check oracle vs mine agreement)
def sample(px):
    return [px[(((112+dy)*240)+100+dx)*3:(((112+dy)*240)+100+dx)*3+3].hex() for dy in range(2) for dx in range(4)]
print('size=%s oracle %s'%(sys.argv[1],sample(o)))
print('        mine   %s'%(sample(m),))
print('        match %s'%('YES' if sample(o)==sample(m) else 'NO'))
PY
rm -rf $T
