#!/usr/bin/env python3
"""Generate a mid-scanline BG0HOFS write probe with a tunable delay.

The probe waits for VCOUNT == 50, burns <ndelay> extra cycles, then writes
BG0HOFS = 64. Where the scroll change becomes visible on line 50 shows how the
reference applies a register write part-way through a scanline.

usage: genraster.py <ndelay> [reg_offset] [value]
  reg_offset defaults to 0x10 (BG0HOFS) and value to 64.
"""
import sys

n = int(sys.argv[1])
reg = int(sys.argv[2], 0) if len(sys.argv) > 2 else 0x10
val = int(sys.argv[3], 0) if len(sys.argv) > 3 else 64
src = open('/task/probe/rasterw.s').read()
src = src.replace("""    mov     r2, #1
2:  subs    r2, r2, #1
    bne     2b""", '\n'.join(['    mov     r0, r0'] * n))

if (reg, val) != (0x10, 64):
    # the mid-line write and the vblank restore both target the chosen register
    src = src.replace("""    mov     r1, #64
    strh    r1, [r12, #0x10]""",
                      '    mov     r1, #%d\n    orr     r1, r1, #%d\n    strh    r1, [r12, #%d]'
                      % (val & 0xFF, val & 0xFF00, reg))
    src = src.replace("""    mov     r1, #0
    strh    r1, [r12, #0x10]""", '    mov     r1, #256\n    strh    r1, [r12, #%d]' % reg)
open('/task/probe/raster_cfg.s', 'w').write(src)
