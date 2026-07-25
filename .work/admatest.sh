#!/bin/bash
# admatest.sh <period> [prescaler]
cd /task
T=/task/.work/tmp/dm$$
rm -rf $T; mkdir -p $T
python3 probe/genadma.py "$@" || exit 1
cp probe/adma_cfg.s $T/cfg.s
(cd $T && /task/probe/build.sh cfg.s 2>&1|grep -i error)
oracle run $T/cfg.gba 60 --dump-audio $T/o.wav >/dev/null 2>&1
/task/target/release/harness $T/cfg.gba 60 --dump-audio $T/m.wav >/dev/null
printf 'period=%-6s presc=%-2s ' "$1" "${2:-0}"
python3 tools/audcmp.py $T/o.wav $T/m.wav 2>/dev/null | grep -E "exact matching" | sed 's/exact matching samples: //'
rm -rf $T
