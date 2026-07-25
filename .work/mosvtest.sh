#!/bin/bash
cd /task
python3 probe/genmosv.py "$@" || exit 1
(cd probe && ./build.sh mosv_cfg.s >/dev/null 2>&1)
T=/tmp/p$$; rm -rf $T; mkdir -p $T/o $T/m; cp probe/${CFG}.gba $T/r.gba
oracle run $T/r.gba 4 --dump-frames $T/o >/dev/null 2>&1
./target/release/harness $T/r.gba 4 --dump-frames $T/m >/dev/null
T=$T python3 - "$@" <<'PY'
import sys
bpp=int(sys.argv[1]); mos=int(sys.argv[2],16); vofs=int(sys.argv[3])
def rd(p):
    d=open(p,'rb').read(); i=d.index(b'255\n')+4; return d[i:]
def dec(px,y):
    o=(y*240+0)*3
    v=(px[o]>>3)|((px[o+1]>>3)<<5)|((px[o+2]>>3)<<10)
    if bpp==4: return (v>>4)*8+(v&15)
    return v
o=[dec(rd('%s/o/frame_00003.ppm'%os.environ['T']+''),y) for y in range(24)]
m=[dec(rd('%s/m/frame_00003.ppm'%os.environ['T']+''),y) for y in range(24)]
print('bpp=%d mosaic=%04X vofs=%d v-size=%d'%(bpp,mos,vofs,((mos>>4)&15)+1))
print(' oracle',o); print(' mine  ',m); print(' match','YES' if o==m else 'NO')
PY
