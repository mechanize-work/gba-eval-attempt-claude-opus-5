#!/bin/bash
cd /task
for bpp in 4 8; do
for flip in 0 1; do
for mos in 0004 0007 000F 0009; do
for hofs in 0 1 3 7 9 11 259; do
python3 probe/genmos.py $bpp 0x$mos $hofs 0 $flip
(cd probe && ./build.sh mos_cfg.s >/dev/null 2>&1)
rm -rf /tmp/mo /tmp/mm; mkdir -p /tmp/mo /tmp/mm
oracle run probe/mos_cfg.gba 4 --dump-frames /tmp/mo >/dev/null 2>&1
./target/release/harness probe/mos_cfg.gba 4 --dump-frames /tmp/mm >/dev/null
python3 - $bpp 0x$mos $hofs $flip <<'PY'
import sys
bpp=int(sys.argv[1]); mos=int(sys.argv[2],16); hofs=int(sys.argv[3]); flip=int(sys.argv[4])
def rd(p):
    d=open(p,'rb').read(); i=d.index(b'255\n')+4; return d[i:]
def dec(px,x):
    o=x*3
    return (px[o]>>3)|((px[o+1]>>3)<<5)|((px[o+2]>>3)<<10)
o=[dec(rd('/tmp/mo/frame_00003.ppm'),x) for x in range(40)]
m=[dec(rd('/tmp/mm/frame_00003.ppm'),x) for x in range(40)]
tag='ok' if o==m else 'DIFF'
print('bpp=%d flip=%d size=%2d hofs=%3d %s'%(bpp,flip,(mos&15)+1,hofs,tag))
if o!=m:
    print('   oracle',o[:20]); print('   mine  ',m[:20])
PY
done
done
done
done
