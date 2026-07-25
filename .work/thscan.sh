#!/bin/bash
cd /task
for TH in 16 12 8 4; do
  sed -i "s/if self.apu.fifo\[fifo\].count <= [0-9]*/if self.apu.fifo[fifo].count <= $TH/" src/sched.rs
  cargo build --release >/dev/null 2>&1
  echo "--- threshold=$TH"
  .work/admarestart.sh 512 | sed 's/reset=0  //'
  .work/admarestart.sh 1024 | sed 's/reset=0  //'
  .work/audprobe.sh adma adma4 2>/dev/null | sed 's/rms.*//'
done
