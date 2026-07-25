#!/bin/bash
# objtweak.sh <feature> <idx> <a0> <a1> <a2> [frames] -- one object with given attributes
cd /task
python3 - "$1" "$2" "$3" "$4" "$5" <<'PY'
import sys
sys.path.insert(0, '/task/probe')
import genppu
feat, idx = sys.argv[1], int(sys.argv[2])
a0, a1, a2 = (int(v, 0) for v in sys.argv[3:6])
cfg = dict(genppu.FEATURES[feat]); cfg['nobj'] = 128
sets = [(i * 8, 0x200) for i in range(128) if i != idx]
sets += [(idx * 8, a0), (idx * 8 + 2, a1), (idx * 8 + 4, a2)]
cfg['setoam'] = sets
genppu.gen('tmptweak', cfg)
PY
rm -rf /task/.work/ocache/pp_tmptweak_*
tools/pcmp.sh probe/pp_tmptweak.gba ${6:-6}
