#!/usr/bin/env python3
"""Generate a DirectSound FIFO probe with a parameterised timer period.

usage: genadma.py <period> [prescaler]
"""
import sys

period = int(sys.argv[1], 0)
presc = int(sys.argv[2]) if len(sys.argv) > 2 else 0
reload_val = (0x10000 - period) & 0xFFFF
src = open('/task/probe/adma.s').read()
src = src.replace("""    mov     r1, #0xFE00
    strh    r1, [r0]
    mov     r1, #0x80
    strh    r1, [r0, #2]""",
"""    mov     r1, #%d
    orr     r1, r1, #%d
    strh    r1, [r0]
    mov     r1, #%d
    strh    r1, [r0, #2]""" % (reload_val & 0xFF, reload_val & 0xFF00, 0x80 | presc))
open('/task/probe/adma_cfg.s', 'w').write(src)
