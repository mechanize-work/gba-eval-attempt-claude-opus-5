#!/bin/bash
# fifofit.sh <period> [lead] [threshold] -- refill timestamps, reference vs ours
cd /task
p=$1; lead=${2:-871}; th=${3:-12}
T=/task/.work/tmp/fq$$; rm -rf $T; mkdir -p $T/o $T/m
python3 probe/genfifo.py $p 24 || exit 1
cp probe/fifo_cfg.s $T/cfg.s
(cd $T && /task/probe/build.sh cfg.s 2>&1 | grep -i error)
oracle run $T/cfg.gba 20 --dump-frames $T/o >/dev/null 2>&1
FIFOLEAD=$lead FIFOTH=$th ./target/release/harness $T/cfg.gba 20 --dump-frames $T/m >/dev/null
python3 - $T <<'PY'
import subprocess, sys
T=sys.argv[1]
def rd(p):
    o=subprocess.run(['python3','/task/probe/read.py',p,'24'],capture_output=True,text=True).stdout.strip().split('\n')
    return [int(l.split()[1]) for l in o]
a=rd(T+'/o/frame_00019.ppm'); b=rd(T+'/m/frame_00019.ppm')
print('  ref ', ' '.join('%6d'%x for x in a[:12]))
print('  mine', ' '.join('%6d'%x for x in b[:12]))
d=[(y-x+65536)%65536 for x,y in zip(a,b)]
d=[x-65536 if x>32768 else x for x in d]
print('  diff', ' '.join('%6d'%x for x in d[:12]), ' all-equal' if all(x==0 for x in d) else '')
PY
rm -rf $T
