#!/bin/bash
# build.sh <name.s> -> <name.gba>
set -e
src=$1
base=${src%.s}
arm-none-eabi-as -mcpu=arm7tdmi -o $base.o $src
arm-none-eabi-ld -Ttext=0x08000000 -o $base.elf $base.o
arm-none-eabi-objcopy -O binary $base.elf $base.raw
python3 - "$base" <<'PY'
import sys
base=sys.argv[1]
hdr=bytearray(open('/task/dev-roms/anguna.gba','rb').read(0xC0))
raw=bytearray(open(base+'.raw','rb').read())
# raw starts at 0x08000000; keep its first instruction (branch), overlay header 0x04..0xBF
out=bytearray(raw)
if len(out)<0xC0: out += bytes(0xC0-len(out))
out[4:0xC0]=hdr[4:0xC0]
# pad to 4-byte
while len(out)%4: out.append(0)
open(base+'.gba','wb').write(bytes(out))
print(base+'.gba', len(out), 'bytes')
PY
