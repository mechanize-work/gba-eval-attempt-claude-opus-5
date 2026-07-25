#!/usr/bin/env python3
"""Generate a mid-scanline BG0HOFS write probe with a tunable delay.

The probe waits for VCOUNT == 50, burns <ndelay> extra cycles, then writes
BG0HOFS = 64. Where the scroll change becomes visible on line 50 shows how the
reference applies a register write part-way through a scanline.

usage: genraster.py <ndelay>
"""
import sys

n = int(sys.argv[1])
src = open('/task/probe/rasterw.s').read()
src = src.replace("""    mov     r2, #1
2:  subs    r2, r2, #1
    bne     2b""", '\n'.join(['    mov     r0, r0'] * n))
open('/task/probe/raster_cfg.s', 'w').write(src)
