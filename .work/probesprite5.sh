#!/bin/bash
# probesprite5.sh <idx> <cost-kind> -- probe sprite with identity affine matrix
#   cost-kind: n8 n16 n32 n64 a8 a16 a32 a64 d64 (a=affine, d=affine double 64)
cd /task
T=/task/.work/tmp/ps5$$
rm -rf $T; mkdir -p $T/o $T/m $T/ob $T/mb
python3 - "$1" "$2" <<'PY'
import sys
sys.path.insert(0,'/task/probe')
import genppu
idx=int(sys.argv[1]); kind=sys.argv[2]
sizes={'8':0,'16':1,'32':2,'64':3}
aff = kind[0] in 'ad'
dbl = kind[0]=='d'
size = sizes[kind[1:]]
a0 = 112 | 0x2000 | (0x100 if aff else 0) | (0x200 if dbl else 0)
a1 = 100 | (size<<14)          # affine slot 0
writes=[(idx*8, a0), (idx*8+2, a1), (idx*8+4, 0x0000)]
# identity matrix in slot 0: PA at 6, PB at 14, PC at 22, PD at 30
writes += [(6, 0x100), (14, 0), (22, 0), (30, 0x100)]
cfg=dict(genppu.FEATURES['obj1d_s0m0']); cfg['nobj']=idx+1; cfg['setoam']=writes
genppu.gen('probespr', cfg)
w2=[(idx*8, 0x200), (idx*8+2, 0), (6, 0x100), (14, 0), (22, 0), (30, 0x100)]
cfg2=dict(genppu.FEATURES['obj1d_s0m0']); cfg2['nobj']=idx+1; cfg2['setoam']=w2
genppu.gen('probesprb', cfg2)
PY
cp probe/pp_probespr.gba $T/r.gba
cp probe/pp_probesprb.gba $T/b.gba
oracle run $T/r.gba 6 --dump-frames $T/o >/dev/null 2>&1
oracle run $T/b.gba 6 --dump-frames $T/ob >/dev/null 2>&1
/task/target/release/harness $T/r.gba 6 --dump-frames $T/m >/dev/null
/task/target/release/harness $T/b.gba 6 --dump-frames $T/mb >/dev/null
T=$T python3 - "$1" "$2" <<'PY'
import os,sys
T=os.environ['T']
def rd(p):
    d=open(p,'rb').read(); i=d.index(b'255\n')+4; return d[i:]
def diff(a,b):
    return sum(1 for y in range(112,178) for x in range(0,240)
               if a[((y*240)+x)*3:((y*240)+x)*3+3]!=b[((y*240)+x)*3:((y*240)+x)*3+3])
o=rd(T+'/o/frame_00004.ppm'); ob=rd(T+'/ob/frame_00004.ppm')
m=rd(T+'/m/frame_00004.ppm'); mb=rd(T+'/mb/frame_00004.ppm')
print('idx=%3s kind=%3s | oracle drew %4d | mine drew %4d'%(sys.argv[1],sys.argv[2],diff(o,ob),diff(m,mb)))
PY
rm -rf $T
