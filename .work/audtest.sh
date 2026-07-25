#!/bin/bash
# audtest.sh "<writes>" [frames]
cd /task
T=/task/.work/tmp/at$$
rm -rf $T; mkdir -p $T
python3 probe/genaud.py "$1" || exit 1
cp probe/aud_cfg.s $T/cfg.s
(cd $T && /task/probe/build.sh cfg.s 2>&1 | grep -i error)
n=${2:-60}
oracle run $T/cfg.gba $n --dump-audio $T/o.wav >/dev/null 2>&1
/task/target/release/harness $T/cfg.gba $n --dump-audio $T/m.wav >/dev/null
printf '%-70s ' "$1"
python3 tools/audcmp.py $T/o.wav $T/m.wav 2>/dev/null | grep -E "exact matching" | sed 's/exact matching samples: //'
rm -rf $T
