#!/bin/bash
# objvary.sh "<off>=<val>,..." [frames] -- objects 77..111 only, with OAM overrides
cd /task
python3 - "$1" <<'PY'
import sys
sys.path.insert(0, '/task/probe')
import genppu
cfg = dict(genppu.FEATURES['objsafe']); cfg['nobj'] = 112
sets = [(i * 8, 0x200) for i in range(77)]
if sys.argv[1]:
    for part in sys.argv[1].split(','):
        off, val = part.split('=')
        sets.append((int(off, 0), int(val, 0)))
cfg['setoam'] = sets
genppu.gen('tmpobj4', cfg)
PY
rm -rf /task/.work/ocache/pp_tmpobj4_*
tools/pcmp.sh probe/pp_tmpobj4.gba ${2:-8}
