#!/bin/bash
# objkeep.sh <keep_list_comma> [frames] -- only the listed objects visible
cd /task
python3 - "$1" <<'PY'
import sys
sys.path.insert(0, '/task/probe')
import genppu
keep = set(int(v) for v in sys.argv[1].split(','))
cfg = dict(genppu.FEATURES['objsafe']); cfg['nobj'] = 128
cfg['setoam'] = [(i * 8, 0x200) for i in range(128) if i not in keep]
genppu.gen('tmpobj6', cfg)
PY
rm -rf /task/.work/ocache/pp_tmpobj6_*
tools/pcmp.sh probe/pp_tmpobj6.gba ${2:-8}
