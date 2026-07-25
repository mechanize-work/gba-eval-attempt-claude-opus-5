#!/bin/bash
# objbud.sh <nfill> <fill_size> <fill_affine> <fill_x> <hblank_free> [fill_shape]
cd /task
python3 probe/genobjbud.py "$@" || exit 1
(cd probe && ./build.sh objbud_cfg.s 2>&1 | grep -i error)
rm -rf /tmp/bo /tmp/bm; mkdir -p /tmp/bo /tmp/bm
oracle run probe/objbud_cfg.gba 4 --dump-frames /tmp/bo >/dev/null 2>&1
./target/release/harness probe/objbud_cfg.gba 4 --dump-frames /tmp/bm >/dev/null
python3 - "$@" <<'PY'
import sys
def rd(p):
    d=open(p,'rb').read(); i=d.index(b'255\n')+4; return d[i:]
def lit(px,x,y=2):
    o=((y*240)+x)*3
    return 1 if px[o]>0x40 else 0
o=rd('/tmp/bo/frame_00003.ppm'); m=rd('/tmp/bm/frame_00003.ppm')
a=[lit(o,k*8) for k in range(30)]
b=[lit(m,k*8) for k in range(30)]
def count(v):
    return sum(v)
print('nfill=%3s size=%s affine=%s x=%4s hbfree=%s shape=%s | oracle markers=%2d mine=%2d %s'%(
    sys.argv[1],sys.argv[2],sys.argv[3],sys.argv[4],sys.argv[5],sys.argv[6] if len(sys.argv)>6 else '0',
    count(a),count(b),'ok' if a==b else 'DIFF'))
if a!=b:
    print('  oracle',''.join(map(str,a)))
    print('  mine  ',''.join(map(str,b)))
PY
