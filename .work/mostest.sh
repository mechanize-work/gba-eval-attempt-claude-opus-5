#!/bin/bash
# mostest.sh <bpp> <mosaic_hex> <hofs> [bg] -- decode oracle vs our mosaic mapping
cd /task
python3 probe/genmos.py "$@" || exit 1
(cd probe && ./build.sh mos_cfg.s >/dev/null 2>&1)
rm -rf /tmp/mo /tmp/mm; mkdir -p /tmp/mo /tmp/mm
oracle run probe/mos_cfg.gba 4 --dump-frames /tmp/mo >/dev/null 2>&1
./target/release/harness probe/mos_cfg.gba 4 --dump-frames /tmp/mm >/dev/null
python3 - "$@" <<'PY'
import sys
bpp=int(sys.argv[1]); mos=int(sys.argv[2],16); hofs=int(sys.argv[3])
def rd(p):
    d=open(p,'rb').read(); i=d.index(b'255\n')+4; return d[i:]
def dec(px,x,y):
    o=(y*240+x)*3
    v=(px[o]>>3)|((px[o+1]>>3)<<5)|((px[o+2]>>3)<<10)
    if bpp==4: return (v>>4)*8 + (v&15)      # bank*8 + px = source x mod 128
    return v                                  # 8bpp index = source x mod 256
o=rd('/tmp/mo/frame_00003.ppm'); m=rd('/tmp/mm/frame_00003.ppm')
so=[dec(o,x,0) for x in range(24)]
sm=[dec(m,x,0) for x in range(24)]
print('bpp=%d mosaic=%04X hofs=%d  h-size=%d'%(bpp,mos,hofs,(mos&15)+1))
print(' oracle', so)
print(' mine  ', sm)
print(' match ', 'YES' if so==sm else 'NO')
PY
