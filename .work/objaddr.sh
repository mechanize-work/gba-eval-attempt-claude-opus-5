#!/bin/bash
# objaddr.sh <bpp> <1d|2d> <shape> <size> <tile> <x> <y> <pattern>
cd /task
python3 probe/genobjaddr.py "$@" || exit 1
(cd probe && ./build.sh objaddr_cfg.s 2>&1 | grep -i error)
T=/tmp/p$$; rm -rf $T; mkdir -p $T/o $T/m; cp probe/${CFG}.gba $T/r.gba
oracle run $T/r.gba 4 --dump-frames $T/o >/dev/null 2>&1
./target/release/harness $T/r.gba 4 --dump-frames $T/m >/dev/null
T=$T python3 - "$@" <<'PY'
import sys
bpp=int(sys.argv[1]); mapping=sys.argv[2]; shape=int(sys.argv[3]); size=int(sys.argv[4])
tile=int(sys.argv[5],0); xpos=int(sys.argv[6]); ypos=int(sys.argv[7])
pat=sys.argv[8] if len(sys.argv)>8 else 't'
sizes={(0,0):(8,8),(0,1):(16,16),(0,2):(32,32),(0,3):(64,64),
       (1,0):(16,8),(1,1):(32,8),(1,2):(32,16),(1,3):(64,32),
       (2,0):(8,16),(2,1):(8,32),(2,2):(16,32),(2,3):(32,64)}
w,h=sizes[(shape,size)]
def rd(p):
    d=open(p,'rb').read(); i=d.index(b'255\n')+4; return d[i:]
def dec(px,x,y):
    o=((y*240)+x)*3
    return (px[o]>>3)|((px[o+1]>>3)<<5)|((px[o+2]>>3)<<10)
o=rd('%s/o/frame_00003.ppm'%os.environ['T']+''); m=rd('%s/m/frame_00003.ppm'%os.environ['T']+'')
print('bpp=%d %s shape=%d size=%d (%dx%d) tile=%d at (%d,%d) pat=%s'%(bpp,mapping,shape,size,w,h,tile,xpos,ypos,pat))
bad=0
for dy in range(0,min(h,20)):
    sy=(ypos+dy)&0xFF
    if sy>=160: continue
    a=[dec(o,xpos+dx,sy) for dx in range(min(w,16))]
    b=[dec(m,xpos+dx,sy) for dx in range(min(w,16))]
    if a!=b:
        bad+=1
        if bad<=4:
            print(' spriterow%2d screeny=%d'%(dy,sy)); print('   oracle',a); print('   mine  ',b)
print('rows differing:',bad)
PY
