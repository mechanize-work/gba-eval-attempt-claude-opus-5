#!/bin/bash
# objbisect2.sh <feature> <nobj> <hide_idx> [frames]
cd /task
python3 - "$1" "$2" "$3" <<'PY'
import sys
sys.path.insert(0, '/task/probe')
import genppu
name, n, hide = sys.argv[1], int(sys.argv[2]), int(sys.argv[3])
cfg = dict(genppu.FEATURES[name]); cfg['nobj'] = n
if hide >= 0:
    cfg['setobj'] = (hide, 0x200, 0, 0)
genppu.gen('tmpobj2', cfg)
PY
rm -rf /task/.work/ocache/pp_tmpobj2_*
tools/pcmp.sh probe/pp_tmpobj2.gba ${4:-8}
