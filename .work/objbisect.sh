#!/bin/bash
# objbisect.sh <feature> <nobj> -- pp_<feature> with only the first <nobj> objects
cd /task
python3 - "$1" "$2" <<'PY'
import sys
sys.path.insert(0, '/task/probe')
import genppu
name, n = sys.argv[1], int(sys.argv[2])
cfg = dict(genppu.FEATURES[name]); cfg['nobj'] = n
genppu.gen('tmpobj', cfg)
PY
rm -rf /task/.work/ocache/pp_tmpobj_*
tools/pcmp.sh probe/pp_tmpobj.gba ${3:-8}
