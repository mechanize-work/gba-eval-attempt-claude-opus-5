#!/bin/bash
cd /task
python3 probe/genobjmos.py "$@" || exit 1
(cd probe && ./build.sh objmos_cfg.s 2>&1 | grep -i error)
T=/tmp/p$$; rm -rf $T; mkdir -p $T/o $T/m; cp probe/${CFG}.gba $T/r.gba
oracle run $T/r.gba 4 --dump-frames $T/o >/dev/null 2>&1
./target/release/harness $T/r.gba 4 --dump-frames $T/m >/dev/null
T=$T python3 - "$@" <<'PY'
import sys
mos=int(sys.argv[1],16); xpos=int(sys.argv[2]); ypos=int(sys.argv[3])
axis=sys.argv[4] if len(sys.argv)>4 else 'x'
def rd(p):
    d=open(p,'rb').read(); i=d.index(b'255\n')+4; return d[i:]
def dec(px,x,y):
    o=((y*240)+x)*3
    return (px[o]>>3)|((px[o+1]>>3)<<5)|((px[o+2]>>3)<<10)
o=rd('%s/o/frame_00003.ppm'%os.environ['T']+''); m=rd('%s/m/frame_00003.ppm'%os.environ['T']+'')
print('mos=%04X (objh=%d objv=%d) x=%d y=%d axis=%s'%(mos,((mos>>8)&15)+1,((mos>>12)&15)+1,xpos,ypos,axis))
if axis=='x':
    a=[dec(o,x,ypos+4) for x in range(xpos,xpos+24)]
    b=[dec(m,x,ypos+4) for x in range(xpos,xpos+24)]
else:
    a=[dec(o,xpos+4,y) for y in range(ypos,ypos+24)]
    b=[dec(m,xpos+4,y) for y in range(ypos,ypos+24)]
print(' oracle',a); print(' mine  ',b); print(' match','YES' if a==b else 'NO')
PY
