#!/bin/bash
# aud.sh <rom> <frames>
cd /task
rom=$1; n=${2:-300}
T=/task/.work/tmp/aud$$
mkdir -p $T
oracle run dev-roms/$rom.gba $n --dump-audio $T/o.wav >/dev/null 2>&1
./target/release/harness dev-roms/$rom.gba $n --dump-audio $T/m.wav >/dev/null
echo "=== $rom"
python3 tools/audcmp.py $T/o.wav $T/m.wav
rm -rf $T
