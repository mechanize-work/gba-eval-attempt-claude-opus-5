#!/bin/bash
# shape3vis.sh <size> -- what does a prohibited shape-3 sprite draw?
cd /task
T=/task/.work/tmp/s3$$
rm -rf $T; mkdir -p $T/o $T/m
python3 probe/genobjaddr.py 8 1d 3 $1 0 100 20 t >/dev/null || exit 1
cp probe/objaddr_cfg.s $T/cfg.s
(cd $T && /task/probe/build.sh cfg.s 2>&1 | grep -i error)
oracle run $T/cfg.gba 4 --dump-frames $T/o >/dev/null 2>&1
/task/target/release/harness $T/cfg.gba 4 --dump-frames $T/m >/dev/null
T=$T python3 - "$1" <<'PY'
import os,sys
T=os.environ['T']
def rd(p):
    d=open(p,'rb').read(); i=d.index(b'255\n')+4; return d[i:]
o=rd(T+'/o/frame_00003.ppm'); m=rd(T+'/m/frame_00003.ppm')
print('shape=3 size=%s at (100,20)'%sys.argv[1])
for y in range(18,26):
    ro=''.join('#' if o[((y*240)+x)*3+1]>0x20 else '.' for x in range(96,140))
    rm=''.join('#' if m[((y*240)+x)*3+1]>0x20 else '.' for x in range(96,140))
    print(' y=%2d oracle %s'%(y,ro))
    print('      mine   %s'%rm)
PY
rm -rf $T
