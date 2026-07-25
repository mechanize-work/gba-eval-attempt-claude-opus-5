#!/bin/bash
# adma2test.sh <period> [reset] -- DMA restart with a new buffer at a given rate
cd /task
T=/task/.work/tmp/d2$$; rm -rf $T; mkdir -p $T
python3 probe/genadma2.py "$@" || exit 1
cp probe/adma2_cfg.s $T/cfg.s
(cd $T && /task/probe/build.sh cfg.s 2>&1|grep -i error)
oracle run $T/cfg.gba 60 --dump-audio $T/o.wav >/dev/null 2>&1
/task/target/release/harness $T/cfg.gba 60 --dump-audio $T/m.wav >/dev/null
printf 'period=%-6s reset=%-2s ' "$1" "${2:-0}"
python3 tools/audcmp.py $T/o.wav $T/m.wav 2>/dev/null | grep -E "exact matching" | sed 's/exact matching samples: //'
rm -rf $T
