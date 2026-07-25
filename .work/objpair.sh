#!/bin/bash
# objpair.sh <keep1> <keep2> ["overrides"] [frames] -- only two objects visible
cd /task
python3 - "$1" "$2" "$3" <<'PY'
import sys
sys.path.insert(0, '/task/probe')
import genppu
k1, k2 = int(sys.argv[1]), int(sys.argv[2])
cfg = dict(genppu.FEATURES['objsafe']); cfg['nobj'] = 128
sets = [(i * 8, 0x200) for i in range(128) if i not in (k1, k2)]
if sys.argv[3]:
    for part in sys.argv[3].split(','):
        off, val = part.split('=')
        sets.append((int(off, 0), int(val, 0)))
cfg['setoam'] = sets
genppu.gen('tmpobj5', cfg)
PY
rm -rf /task/.work/ocache/pp_tmpobj5_*
tools/pcmp.sh probe/pp_tmpobj5.gba ${4:-8}
