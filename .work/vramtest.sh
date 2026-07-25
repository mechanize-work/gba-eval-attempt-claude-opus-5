#!/bin/bash
# vramtest.sh <mode> <op> [dispcnt_extra] [line] -- access cost vs position in the line
cd /task
T=/task/.work/tmp/vr$$; rm -rf $T; mkdir -p $T/o $T/m
python3 probe/genvram.py "$@" || exit 1
cp probe/vram_cfg.s $T/cfg.s
(cd $T && /task/probe/build.sh cfg.s 2>&1 | grep -i error)
oracle run $T/cfg.gba 4 --dump-frames $T/o >/dev/null 2>&1
./target/release/harness $T/cfg.gba 4 --dump-frames $T/m >/dev/null
T=$T A="$*" python3 - <<'PY'
import os, subprocess
T=os.environ['T']
def rd(p):
    o=subprocess.run(['python3','/task/probe/read.py',p,'32'],capture_output=True,text=True).stdout.strip().split('\n')
    v=[int(l.split()[2],16) for l in o]
    return [(x & 0xFFFF, x >> 16) for x in v]
a=rd(T+'/o/frame_00003.ppm'); b=rd(T+'/m/frame_00003.ppm')
print('%s' % os.environ['A'])
print('  oracle', ' '.join('%d:%d' % t for t in a))
print('  mine  ', ' '.join('%d:%d' % t for t in b))
PY
rm -rf $T
