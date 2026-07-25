#!/bin/bash
cd /task
for bpp in 4 8; do
for mos in 00D7 00C7 0037 00F1 0093; do
for ofs in 1 257 428; do
python3 probe/genmos.py $bpp 0x$mos $ofs 0 0
(cd probe && ./build.sh mos_cfg.s >/dev/null 2>&1)
python3 probe/genmosv.py $bpp 0x$mos $ofs 0 0
(cd probe && ./build.sh mosv_cfg.s >/dev/null 2>&1)
rm -rf /tmp/mo /tmp/mm; mkdir -p /tmp/mo /tmp/mm
oracle run probe/mos_cfg.gba 4 --dump-frames /tmp/mo >/dev/null 2>&1
./target/release/harness probe/mos_cfg.gba 4 --dump-frames /tmp/mm >/dev/null
rm -rf /tmp/mo2 /tmp/mm2; mkdir -p /tmp/mo2 /tmp/mm2
oracle run probe/mosv_cfg.gba 4 --dump-frames /tmp/mo2 >/dev/null 2>&1
./target/release/harness probe/mosv_cfg.gba 4 --dump-frames /tmp/mm2 >/dev/null
python3 - $bpp 0x$mos $ofs <<'PY'
import sys
bpp=int(sys.argv[1]); mos=int(sys.argv[2],16); ofs=int(sys.argv[3])
def rd(p):
    d=open(p,'rb').read(); i=d.index(b'255\n')+4; return d[i:]
def decx(px,x):
    o=x*3
    return (px[o]>>3)|((px[o+1]>>3)<<5)|((px[o+2]>>3)<<10)
def decy(px,y):
    o=(y*240)*3
    return (px[o]>>3)|((px[o+1]>>3)<<5)|((px[o+2]>>3)<<10)
ox=[decx(rd('/tmp/mo/frame_00003.ppm'),x) for x in range(40)]
mx=[decx(rd('/tmp/mm/frame_00003.ppm'),x) for x in range(40)]
oy=[decy(rd('/tmp/mo2/frame_00003.ppm'),y) for y in range(40)]
my=[decy(rd('/tmp/mm2/frame_00003.ppm'),y) for y in range(40)]
print('bpp=%d mos=%04X (h=%d v=%d) ofs=%3d  x:%s y:%s'%(
  bpp,mos,(mos&15)+1,((mos>>4)&15)+1,ofs,'ok' if ox==mx else 'DIFF','ok' if oy==my else 'DIFF'))
if ox!=mx:
    print('   x oracle',ox[:16]); print('   x mine  ',mx[:16])
if oy!=my:
    print('   y oracle',oy[:16]); print('   y mine  ',my[:16])
PY
done
done
done
