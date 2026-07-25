#!/bin/bash
cd /task
for p in "$@"; do
  T=/task/.work/tmp/ap$$
  mkdir -p $T
  oracle run probe/$p.gba 60 --dump-audio $T/o.wav >/dev/null 2>&1
  ./target/release/harness probe/$p.gba 60 --dump-audio $T/m.wav >/dev/null
  printf '%-12s ' $p
  python3 tools/audcmp.py $T/o.wav $T/m.wav 2>/dev/null | grep -E "exact matching|rms" | tr '\n' ' '
  echo
  rm -rf $T
done
