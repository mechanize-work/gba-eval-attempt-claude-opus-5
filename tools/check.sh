#!/bin/bash
# check.sh [frames] [roms...]  -- compare our emulator against the oracle
cd /task
N=${1:-120}
shift
ROMS=${@:-"anguna another-world meteorain trogdor xniq"}
for rom in $ROMS; do
  rm -rf /tmp/co /tmp/cm; mkdir -p /tmp/co /tmp/cm
  oracle run dev-roms/$rom.gba $N --dump-frames /tmp/co >/dev/null 2>&1
  ./target/release/harness dev-roms/$rom.gba $N --dump-frames /tmp/cm >/dev/null
  echo "=== $rom"
  python3 tools/cmp.py /tmp/co /tmp/cm | head -6
done
