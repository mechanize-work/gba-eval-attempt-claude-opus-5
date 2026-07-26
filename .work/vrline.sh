#!/bin/bash
# vrline.sh <mode> <extra> [op] [line] [pad] [off] [base] [bgcnt]
# One run: where in the scanline each access landed and what the oracle charged.
cd /task
mode=$1; extra=$2; op=${3:-strh}; line=${4:-60}; pad=${5:-15}; off=${6:-0}
base=${7:-5}; bgcnt=${8:-0}; nobj=${9:-0}
T=/task/.work/tmp/vl$$; rm -rf $T; mkdir -p $T/o
python3 probe/genvram.py $mode $op $extra $line $off $pad 32 $bgcnt $nobj || exit 1
cp probe/vram_cfg.s $T/cfg.s
(cd $T && /task/probe/build.sh cfg.s >/dev/null 2>&1)
oracle run $T/cfg.gba 4 --dump-frames $T/o >/dev/null 2>&1
c0=$(WATCH=6000000 ./target/release/harness $T/cfg.gba 4 2>&1 >/dev/null | grep '^VC' | head -1 | sed 's/VC c=//;s/ .*//')
T=$T C0=$c0 BASE=$base python3 - <<'PY'
import os, subprocess
T=os.environ['T']; c0=int(os.environ['C0']); base=int(os.environ['BASE'])
o=subprocess.run(['python3','/task/probe/read.py',T+'/o/frame_00003.ppm','32'],
                 capture_output=True,text=True).stdout.strip().split('\n')
v=[int(l.split()[2],16) for l in o]
s0=v[0]&0xFFFF
out=[]
for x in v:
    st=x&0xFFFF; cost=x>>16
    c=(c0+st-s0)
    out.append('%d/%d:%d' % (c, c%1232, cost-base))
print(' '.join(out))
PY
rm -rf $T
