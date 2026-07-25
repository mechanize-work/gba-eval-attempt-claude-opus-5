#!/bin/bash
cd /task
for TH in 16 12; do
  sed -i "s/if self.apu.fifo\[fifo\].count <= [0-9]*/if self.apu.fifo[fifo].count <= $TH/" src/sched.rs
  cargo build --release >/dev/null 2>&1
  echo "--- threshold=$TH"
  for p in 512 700 924 1024; do .work/admarestart.sh $p | sed 's/reset=0  //' | head -1; done
  .work/aud.sh anguna 200 2>&1 | grep -E "exact"
done
