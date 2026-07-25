#!/bin/bash
cd /task
for bpp in 4 8; do
for mos in 0001 0003 0007 0002; do
for hofs in 0 1 2 3 4 5 6 7 8 9; do
python3 probe/genmos.py $bpp 0x$mos $hofs
(cd probe && ./build.sh mos_cfg.s >/dev/null 2>&1)
rm -rf /tmp/mo /tmp/mm; mkdir -p /tmp/mo /tmp/mm
oracle run probe/mos_cfg.gba 4 --dump-frames /tmp/mo >/dev/null 2>&1
./target/release/harness probe/mos_cfg.gba 4 --dump-frames /tmp/mm >/dev/null
python3 - $bpp 0x$mos $hofs <<'PY'
import sys
bpp=int(sys.argv[1]); mos=int(sys.argv[2],16); hofs=int(sys.argv[3])
def rd(p):
    d=open(p,'rb').read(); i=d.index(b'255\n')+4; return d[i:]
def dec(px,x,y=0):
    o=(y*240+x)*3
    v=(px[o]>>3)|((px[o+1]>>3)<<5)|((px[o+2]>>3)<<10)
    return v
def prof(px):
    vals=[dec(px,x) for x in range(40)]
    return vals
o=prof(rd('/tmp/mo/frame_00003.ppm')); m=prof(rd('/tmp/mm/frame_00003.ppm'))
def bounds(v):
    return [x for x in range(1,len(v)) if v[x]!=v[x-1]]
print('bpp=%d size=%2d hofs=%d | oracle bnd %s | mine bnd %s | %s'%(
    bpp,(mos&15)+1,hofs,bounds(o)[:6],bounds(m)[:6],'ok' if o==m else 'DIFF'))
PY
done
done
done
