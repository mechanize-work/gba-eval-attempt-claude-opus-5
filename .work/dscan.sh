#!/bin/bash
cd /task
for L in 256 512 768 1024; do
  sed -i "s/pub const FIFO_DMA_DELAY: i32 = .*/pub const FIFO_DMA_DELAY: i32 = $L;/" src/gba.rs
  cargo build --release >/dev/null 2>&1
  printf 'DELAY=%-5s ' $L
  for p in 512 700 924 1024; do .work/admarestart.sh $p | head -1 | sed 's/.*differing/d/;s/| first.*//' | tr -d '\n'; done
  echo
done
