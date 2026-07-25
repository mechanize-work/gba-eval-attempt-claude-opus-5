#!/bin/bash
# psgfit.sh <freq> -- which trigger leads reproduce the reference for this frequency
cd /task
f=$1
T=/task/.work/tmp/pf$$; rm -rf $T; mkdir -p $T
x=$(python3 -c "print(hex(0x8000 | $f))")
python3 probe/genaud.py "0x24=0x80,0x20=0x1177,0x22=2,2=0xF080,4=$x" || exit 1
cp probe/aud_cfg.s $T/cfg.s
(cd $T && /task/probe/build.sh cfg.s 2>&1 | grep -i error)
oracle run $T/cfg.gba 60 --dump-audio $T/o.wav >/dev/null 2>&1
best=""
for l in $(seq ${2:-0} ${3:-64} ${4:-2048}); do
  PSGLEAD=$l ./target/release/harness $T/cfg.gba 60 --dump-audio $T/m.wav >/dev/null
  e=$(python3 tools/audcmp.py $T/o.wav $T/m.wav 2>/dev/null | sed -n 2p | grep -o "([0-9.]*%)")
  [ "$e" = "(100.00%)" ] && best="$best $l"
done
p=$(python3 -c "print((2048-$f)*16)")
echo "freq=$f period=$p  exact leads:$best"
rm -rf $T
