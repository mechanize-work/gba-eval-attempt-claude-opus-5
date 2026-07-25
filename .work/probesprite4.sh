#!/bin/bash
# probesprite4.sh <idx> <size> <a0extra> -- controlled probe sprite at a given OAM index
cd /task
T=/task/.work/tmp/ps4$$
rm -rf $T; mkdir -p $T/o $T/m $T/ob $T/mb
python3 - "$1" "$2" "$3" <<'PY'
import sys
sys.path.insert(0,'/task/probe')
import genppu
idx=int(sys.argv[1]); size=int(sys.argv[2]); extra=int(sys.argv[3],0)
cfg=dict(genppu.FEATURES['obj1d_s0m0']); cfg['nobj']=idx+1
cfg['setobj']=(idx, 112 | 0x2000 | extra, 100 | (size<<14), 0x0000)
genppu.gen('probespr', cfg)
cfg2=dict(genppu.FEATURES['obj1d_s0m0']); cfg2['nobj']=idx+1
cfg2['setobj']=(idx, 0x200, 0, 0)
genppu.gen('probesprb', cfg2)
PY
cp probe/pp_probespr.gba $T/r.gba
cp probe/pp_probesprb.gba $T/b.gba
oracle run $T/r.gba 6 --dump-frames $T/o >/dev/null 2>&1
oracle run $T/b.gba 6 --dump-frames $T/ob >/dev/null 2>&1
/task/target/release/harness $T/r.gba 6 --dump-frames $T/m >/dev/null
/task/target/release/harness $T/b.gba 6 --dump-frames $T/mb >/dev/null
T=$T python3 - "$1" "$2" "$3" <<'PY'
import os,sys
T=os.environ['T']
def rd(p):
    d=open(p,'rb').read(); i=d.index(b'255\n')+4; return d[i:]
def diff(a,b,y0,y1):
    return sum(1 for y in range(y0,y1) for x in range(0,240)
               if a[((y*240)+x)*3:((y*240)+x)*3+3]!=b[((y*240)+x)*3:((y*240)+x)*3+3])
o=rd(T+'/o/frame_00004.ppm'); ob=rd(T+'/ob/frame_00004.ppm')
m=rd(T+'/m/frame_00004.ppm'); mb=rd(T+'/mb/frame_00004.ppm')
print('idx=%s size=%s extra=%s | oracle drew %4d px | mine drew %4d px'%(
    sys.argv[1],sys.argv[2],sys.argv[3],diff(o,ob,112,120),diff(m,mb,112,120)))
PY
rm -rf $T
