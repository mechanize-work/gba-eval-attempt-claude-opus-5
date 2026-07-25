#!/bin/bash
# objbisect3.sh <feature> <nobj> <hide_upto> [frames] -- hide objects 0..hide_upto-1
cd /task
python3 - "$1" "$2" "$3" <<'PY'
import sys
sys.path.insert(0, '/task/probe')
import genppu
name, n, hide = sys.argv[1], int(sys.argv[2]), int(sys.argv[3])
cfg = dict(genppu.FEATURES[name]); cfg['nobj'] = n
cfg['setoam'] = [(i * 8, 0x200) for i in range(hide)]
genppu.gen('tmpobj3', cfg)
PY
rm -rf /task/.work/ocache/pp_tmpobj3_*
tools/pcmp.sh probe/pp_tmpobj3.gba ${4:-8}
