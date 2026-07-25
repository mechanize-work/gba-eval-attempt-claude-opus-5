#!/bin/bash
cd /task
for f in bg0 bgonly bg2aff bgblend bgwin bgmosaic objonly objsafe objsafe2 obj1d_s0m0 obj2d_s0m0 objblend objwin objmos all; do
  tools/pcmp.sh probe/pp_$f.gba ${1:-30}
done
for rom in anguna another-world meteorain trogdor xniq; do
  tools/pcmp.sh dev-roms/$rom.gba ${2:-150}
done
