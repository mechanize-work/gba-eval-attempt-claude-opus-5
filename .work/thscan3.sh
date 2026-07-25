#!/bin/bash
cd /task
for TH in 13 14 15; do
  sed -i "s/if self.apu.fifo\[fifo\].count <= [0-9]*/if self.apu.fifo[fifo].count <= $TH/" src/sched.rs
  cargo build --release >/dev/null 2>&1
  printf 'TH=%-3s ' $TH
  .work/aud.sh anguna 200 2>&1 | grep exact | sed 's/exact matching samples: //' | tr -d '\n'
  printf ' | probes: '
  for p in 512 1024; do .work/admarestart.sh $p | head -1 | sed 's/.*differing *//;s/| first.*//' | tr -d '\n'; printf ' '; done
  echo
done
