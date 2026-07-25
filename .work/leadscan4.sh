#!/bin/bash
cd /task
for L in 840 856 872 888 904 920; do
  sed -i "s/pub const FIFO_LEAD: u32 = .*/pub const FIFO_LEAD: u32 = $L;/" src/gba.rs
  cargo build --release >/dev/null 2>&1
  printf 'LEAD=%-5s ' $L
  .work/admatest.sh 517 | tr -d '\n'; printf ' | '
  .work/admatest.sh 1063 | sed 's/period=1063  presc=0 //'
done
