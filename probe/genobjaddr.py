#!/usr/bin/env python3
"""Generate an OBJ tile-addressing probe.

OBJ VRAM is filled so that every byte encodes part of its own address; the
rendered sprite therefore decodes to "which VRAM byte did this pixel read".

usage: genobjaddr.py <bpp> <1d|2d> <shape> <size> <tile> <x> <y> <pattern>
  pattern: t = byte holds (offset/32) & 0xFF  (which 32-byte block)
           o = byte holds offset & 0x1F       (offset inside the block)
"""
import sys

bpp = int(sys.argv[1])
mapping = sys.argv[2]
shape = int(sys.argv[3])
size = int(sys.argv[4])
tile = int(sys.argv[5], 0)
xpos = int(sys.argv[6])
ypos = int(sys.argv[7])
pattern = sys.argv[8] if len(sys.argv) > 8 else 't'

TMPL = r'''
.arm
.section .text
.global _start
_start:
    b       main
    .space  0xBC
main:
    mov     sp, #0x03000000
    orr     sp, sp, #0x7F00
    mov     r12, #0x04000000
    @ obj palette: colour[i] = i (both banks identical so the palette bank does
    @ not disturb the decode for 4bpp)
    mov     r0, #0x05000000
    orr     r0, r0, #0x200
    mov     r2, #0
1:  and     r3, r2, #0xFF
    strh    r3, [r0], #2
    add     r2, r2, #1
    cmp     r2, #256
    blo     1b
    @ fill obj vram 0x06010000..0x06017FFF
    mov     r0, #0x06000000
    orr     r0, r0, #0x10000
    mov     r2, #0                 @ offset
2:  %(fill)s
    strh    r4, [r0], #2
    add     r2, r2, #2
    mov     r3, #0x8000
    cmp     r2, r3
    blo     2b
    @ OAM
    mov     r0, #0x07000000
    mov     r1, #%(ypos)d
    orr     r1, r1, #%(a0bits)d
    strh    r1, [r0]
    mov     r1, #%(xlo)d
    orr     r1, r1, #%(xhi)d
    orr     r1, r1, #%(a1bits)d
    strh    r1, [r0, #2]
    mov     r1, #%(tlo)d
    orr     r1, r1, #%(thi)d
    strh    r1, [r0, #4]
    mov     r2, #1
9:  add     r1, r0, r2, lsl #3
    mov     r5, #0x200
    strh    r5, [r1]
    mov     r5, #0
    strh    r5, [r1, #2]
    add     r2, r2, #1
    cmp     r2, #128
    blo     9b
    mov     r1, #0x1000
    orr     r1, r1, #%(mapbit)d
    strh    r1, [r12]
    mov     r1, #0
    strh    r1, [r12, #0x4C]
99: b       99b
'''

# byte(offset) = (offset / 32) & 0xFF  -> identifies the 32-byte block
FILL_T = r'''mov     r4, r2, lsr #5
    and     r4, r4, #0xFF
    orr     r4, r4, r4, lsl #8'''

# byte(offset) = offset & 0x1F -> identifies the position inside the block
FILL_O = r'''and     r4, r2, #0x1F
    add     r5, r4, #1
    and     r5, r5, #0x1F
    orr     r4, r4, r5, lsl #8'''

src = TMPL % dict(
    fill=FILL_T if pattern == 't' else FILL_O,
    ypos=ypos & 0xFF,
    a0bits=(0x2000 if bpp == 8 else 0) | (shape << 14),
    xlo=xpos & 0xFF,
    xhi=xpos & 0x100,
    a1bits=size << 14,
    tlo=tile & 0xFF,
    thi=tile & 0xF00,
    mapbit=0x40 if mapping == '1d' else 0,
)
open('/task/probe/objaddr_cfg.s', 'w').write(src)
