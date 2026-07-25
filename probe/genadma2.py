#!/usr/bin/env python3
"""Generate a DirectSound probe that restarts the FIFO DMA with a new source.

The first buffer holds a square pattern, the second a distinctive one, so the
sample at which the new buffer becomes audible shows how the reference treats
the FIFO contents when a sound DMA is re-enabled.

usage: genadma2.py <period> [reset_fifo]
  reset_fifo: 1 to also set the FIFO reset bit in SOUNDCNT_H at the restart
"""
import sys

period = int(sys.argv[1], 0)
reset_fifo = int(sys.argv[2]) if len(sys.argv) > 2 else 0
reload_val = (0x10000 - period) & 0xFFFF

src = open('/task/probe/adma.s').read()

# timer period
src = src.replace("""    mov     r1, #0xFE00
    strh    r1, [r0]
    mov     r1, #0x80
    strh    r1, [r0, #2]""",
"""    mov     r1, #%d
    orr     r1, r1, #%d
    strh    r1, [r0]
    mov     r1, #0x80
    strh    r1, [r0, #2]""" % (reload_val & 0xFF, reload_val & 0xFF00))

# second buffer at 0x02002000: 0x40 for 4 bytes then 0xC0 for 4, i.e. a much
# faster square so the switch is obvious
fill2 = """
    @ second buffer at 0x02002000: alternating 4 bytes +64 / 4 bytes -64
    mov     r1, #0x02000000
    orr     r1, r1, #0x2000
    mov     r3, #0
2:  str     r4, [r1], #4
    str     r5, [r1], #4
    add     r3, r3, #8
    cmp     r3, #0x1000
    blo     2b
"""
src = src.replace("""    @ wait 40 frames""", fill2 + """    @ wait 40 frames""")

# after the settle, wait 8 more frames then restart the DMA with the new source
restart = """
    @ wait 8 frames, then restart DMA1 from the second buffer
    mov     r5, #8
    mov     r6, #0x04000000
7:  ldrh    r1, [r6, #6]
    cmp     r1, #100
    bne     7b
6:  ldrh    r1, [r6, #6]
    cmp     r1, #100
    beq     6b
    subs    r5, r5, #1
    bne     7b
    mov     r0, #0x04000000
    orr     r0, r0, #0xBC
    mov     r1, #0
    strh    r1, [r0, #10]          @ DMA1CNT_H = 0 (disable)
%(reset)s    mov     r1, #0x02000000
    orr     r1, r1, #0x2000
    str     r1, [r0]               @ new source
    mov     r1, #0xB600
    strh    r1, [r0, #10]          @ re-enable
""" % dict(reset=("""    mov     r2, #0x04000000
    orr     r2, r2, #0x82
    mov     r1, #0x0B
    mov     r1, r1, lsl #8
    orr     r1, r1, #0x04
    orr     r1, r1, #0x0800        @ FIFO A reset
    strh    r1, [r2]
""" if reset_fifo else ""))

src = src.replace("""1:  b       1b""", restart + """1:  b       1b""")
open('/task/probe/adma2_cfg.s', 'w').write(src)
