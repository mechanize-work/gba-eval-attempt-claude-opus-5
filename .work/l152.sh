#!/bin/bash
# l152.sh [idx,...] -- rebuild the object set that truncates obj90 on line 152
cd /task
KEEP=${1:-2,14,49,53,66,87,90}
KEEP=$KEEP python3 - > /tmp/objargs.txt <<'PY'
import os
objs = {2:('0x3094','0xEEE3'),14:('0x2084','0xA413'),49:('0x1320','0xC7FF'),
        53:('0x0370','0xC00F'),66:('0x2194','0xC5E3'),87:('0x1398','0xD017'),
        90:('0x0174','0xD643')}
keep = set(int(x) for x in os.environ['KEEP'].split(',') if x)
out=[]
for i in range(91):
    if i in objs and i in keep: out.append('%s,%s,0x0000' % objs[i])
    else: out.append('0x0200,0x0000,0x0000')
print(' '.join(out))
PY
args=$(cat /tmp/objargs.txt)
T=/task/.work/tmp/l152_$$; rm -rf $T; mkdir -p $T/o $T/m
python3 probe/genobj2.py 0x0040 $args || exit 1
cp probe/obj2_cfg.s $T/cfg.s
(cd $T && /task/probe/build.sh cfg.s 2>&1|grep -i error)
oracle run $T/cfg.gba 4 --dump-frames $T/o >/dev/null 2>&1
./target/release/harness $T/cfg.gba 4 --dump-frames $T/m >/dev/null
T=$T K=$KEEP python3 - <<'PY'
import os,sys; sys.path.insert(0,'/task/tools')
from cmp import read_ppm
T=os.environ['T']
a=read_ppm(T+'/o/frame_00003.ppm'); b=read_ppm(T+'/m/frame_00003.ppm')
def c(P,x,y):
    i=(y*240+x)*3; return (P[i]>>3)|((P[i+1]>>3)<<5)|((P[i+2]>>3)<<10)
tot=0; rows=[]
for y in range(160):
    d=[x for x in range(240) if c(a,x,y)!=c(b,x,y)]
    if d: tot+=len(d); rows.append((y,d[0],d[-1],len(d)))
print('%-28s total %4d  %s' % (os.environ['K'], tot, rows[:2]))
PY
rm -rf $T
