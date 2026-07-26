#!/bin/bash
# objkeepf.sh <feature> <keep_list> [frames]
cd /task
python3 - "$1" "$2" <<'PY'
import sys
sys.path.insert(0, '/task/probe')
import genppu
feat = sys.argv[1]
keep = set(int(v) for v in sys.argv[2].split(','))
cfg = dict(genppu.FEATURES[feat]); cfg['nobj'] = 128
cfg['setoam'] = [(i * 8, 0x200) for i in range(128) if i not in keep]
genppu.gen('tmpkeep', cfg)
PY
rm -rf /task/.work/ocache/pp_tmpkeep_*
tools/pcmp.sh probe/pp_tmpkeep.gba ${3:-6}
