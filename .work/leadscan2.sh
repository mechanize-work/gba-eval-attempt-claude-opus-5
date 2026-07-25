#!/bin/bash
cd /task
for L in 640 768 896 1024; do
  sed -i "s/pub const FIFO_LEAD: u32 = .*/pub const FIFO_LEAD: u32 = $L;/" src/gba.rs
  cargo build --release >/dev/null 2>&1
  echo "--- FIFO_LEAD=$L"
  for p in 512 1024 1064 924 700; do .work/admastart.sh $p; done
done
