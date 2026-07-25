#!/bin/bash
# objbud.sh <nfill> <fill_size> <fill_affine> <fill_x> <hblank_free> [shape] [y] [dbl]
cd /task
T=/task/.work/tmp/pb$$
rm -rf $T; mkdir -p $T/o $T/m
python3 probe/genobjbud.py "$@" > /dev/null || exit 1
cp probe/objbud_cfg.s $T/cfg.s
(cd $T && /task/probe/build.sh cfg.s 2>&1 | grep -i error)
oracle run $T/cfg.gba 4 --dump-frames $T/o >/dev/null 2>&1
/task/target/release/harness $T/cfg.gba 4 --dump-frames $T/m >/dev/null
MARKY=${10:-0} T=$T python3 - "$@" <<'PY'
import sys, os
T=os.environ['T']
def rd(p):
    d=open(p,'rb').read(); i=d.index(b'255\n')+4; return d[i:]
def lit(px,x,y=int(os.environ.get('MARKY','0'))+2):
    o=((y*240)+x)*3
    return 1 if px[o]>0x40 else 0
o=rd(T+'/o/frame_00003.ppm'); m=rd(T+'/m/frame_00003.ppm')
a=[lit(o,k*8) for k in range(30)]
b=[lit(m,k*8) for k in range(30)]
if os.environ.get('ROWS'):
    for y in range(0,8):
        ra=sum(1 if o[(((y)*240)+k*8)*3]>0x40 else 0 for k in range(30))
        rb=sum(1 if m[(((y)*240)+k*8)*3]>0x40 else 0 for k in range(30))
        print('   row%d oracle=%2d mine=%2d'%(y,ra,rb))
args=(sys.argv+['0']*11)[1:12]
print('nfill=%3s size=%s aff=%s x=%4s hb=%s shape=%s y=%3s dbl=%s n2=%s marky=%s | oracle=%2d mine=%2d %s'%(
    args[0],args[1],args[2],args[3],args[4],args[5],args[6],args[7],args[8],args[9],sum(a),sum(b),'ok' if a==b else 'DIFF'))
if a!=b:
    print('  oracle',''.join(map(str,a)))
    print('  mine  ',''.join(map(str,b)))
PY
rm -rf $T
