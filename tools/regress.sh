#!/bin/bash
# regress.sh [frames] -- run the whole comparison suite against the oracle.
#
# Prints one line per check. Everything except the known gaps listed in NOTES.md
# should report zero differences.
cd /task
FRAMES=${1:-300}
T=/task/.work/tmp/regress$$
rm -rf $T; mkdir -p $T
trap "rm -rf $T" EXIT

cargo build --release --quiet 2>&1 | grep -E "^error" && exit 1
cargo build --release --quiet --lib --target wasm32-unknown-unknown 2>&1 | grep -E "^error" && exit 1

echo "== selftest (native vs wasm)"
n=$(./target/release/harness --selftest 8)
w=$(wasmtime run --invoke emu_selftest target/wasm32-unknown-unknown/release/gba_emu.wasm 8 2>/dev/null)
echo "   native=$n wasm=$w $([ "$n" = "$w" ] && echo ok || echo MISMATCH)"

echo "== CPU conformance"
rm -rf $T/o $T/m; mkdir -p $T/o $T/m
oracle run probe/cputest.gba 20 --dump-frames $T/o >/dev/null 2>&1
./target/release/harness probe/cputest.gba 20 --dump-frames $T/m >/dev/null
paste <(python3 probe/read.py $T/o/frame_00019.ppm 45) \
      <(python3 probe/read.py $T/m/frame_00019.ppm 45 | awk '{print $3}') |
  awk '{if ($3 != $4) bad++} END {printf "   %d of 45 hashes differ\n", bad+0}'

echo "== cycle timing"
rm -rf $T/o $T/m; mkdir -p $T/o $T/m
python3 probe/gentiming.py > /tmp/tnames.txt
oracle run probe/timing2.gba 340 --dump-frames $T/o >/dev/null 2>&1
./target/release/harness probe/timing2.gba 340 --dump-frames $T/m >/dev/null
python3 tools/tcmp.py $T/o/frame_00339.ppm $T/m/frame_00339.ppm 2>/dev/null |
  awk '/SLOPE/ {s++} /OFFSET/ {o++} END {printf "   %d slope, %d offset differences\n", s+0, o+0}'

echo "== PPU sweeps"
bash tools/allprobes.sh 30 "$FRAMES" 2>/dev/null | sed 's/^/   /'

echo "== audio probes"
for p in apsg apsg0 apsg1 apsg2 apsg3 apsgF apsgf0 awave anoise anF anW adma adma2 adma3 adma4; do
  .work/audprobe.sh $p 2>/dev/null | sed 's/rms.*//;s/^/   /'
done

echo "== dev-rom audio ($FRAMES frames)"
for rom in anguna another-world meteorain trogdor xniq; do
  printf '   %-14s ' $rom
  .work/aud.sh $rom "$FRAMES" 2>/dev/null | grep exact | sed 's/exact matching samples: //'
done
