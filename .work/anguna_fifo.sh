#!/bin/bash
# Look at anguna's FIFO state around the DMA restart at ~cycle 35.31M
cd /task
WATCH=0x40000C6 ./target/release/harness dev-roms/anguna.gba 200 2>&1 >/dev/null | awk -F'[= ]' '$2>35300000 && $2<35400000' | head -8
