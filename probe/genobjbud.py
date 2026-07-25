#!/usr/bin/env python3
"""Generate an OBJ cycle-budget probe.

A number of transparent "filler" sprites consume the per-scanline object budget;
a row of 8x8 opaque markers after them shows how much budget was left. The count
of visible markers therefore measures the budget model exactly.

usage: genobjbud.py <nfill> <fill_size> <fill_affine> <fill_x> <hblank_free> [fill_shape]
"""
import sys

nfill = int(sys.argv[1])
fill_size = int(sys.argv[2])
fill_affine = int(sys.argv[3])
fill_x = int(sys.argv[4])
hbfree = int(sys.argv[5])
fill_shape = int(sys.argv[6]) if len(sys.argv) > 6 else 0
fill_y = int(sys.argv[7]) if len(sys.argv) > 7 else 0
fill_dbl = int(sys.argv[8]) if len(sys.argv) > 8 else 0
nfill2 = int(sys.argv[9]) if len(sys.argv) > 9 else 0
mark_y = int(sys.argv[10]) if len(sys.argv) > 10 else 0
pa = int(sys.argv[11], 0) if len(sys.argv) > 11 else 0x100
disp_extra = int(sys.argv[12], 0) if len(sys.argv) > 12 else 0
opaque = int(sys.argv[13]) if len(sys.argv) > 13 else 0

NMARK = 30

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
    @ obj palette entry 1 = white
    mov     r0, #0x05000000
    orr     r0, r0, #0x200
    mov     r1, #0
    strh    r1, [r0]
    mov     r1, #0x7F00
    orr     r1, r1, #0xFF
    strh    r1, [r0, #2]
    @ clear obj vram, then fill the marker tile (index 256) with colour 1
    mov     r0, #0x06000000
    orr     r0, r0, #0x10000
    mov     r1, #0
    mov     r2, #0
1:  strh    r1, [r0], #2
    add     r2, r2, #2
    mov     r3, #0x8000
    cmp     r2, r3
    blo     1b
    mov     r0, #0x06000000
    orr     r0, r0, #0x10000
    orr     r0, r0, #0x2000        @ tile 256 (4bpp, 32 bytes each)
    mov     r1, #0x1100
    orr     r1, r1, #0x11
    mov     r2, #0
2:  strh    r1, [r0], #2
    add     r2, r2, #2
    cmp     r2, #32
    blo     2b
    @ affine params: identity in every slot
    mov     r0, #0x07000000
    mov     r1, #%(palo)d
    orr     r1, r1, #%(pahi)d
    mov     r2, #0
3:  add     r3, r0, r2, lsl #5
    strh    r1, [r3, #6]
    strh    r1, [r3, #30]
    mov     r4, #0
    strh    r4, [r3, #14]
    strh    r4, [r3, #22]
    add     r2, r2, #1
    cmp     r2, #32
    blo     3b
    @ filler sprites 0..nfill-1: transparent, y=0
    mov     r0, #0x07000000
    mov     r2, #0
    cmp     r2, #%(nfill)d
    bhs     5f
4:  add     r3, r0, r2, lsl #3
    mov     r4, #%(fy)d
    orr     r4, r4, #%(fa0)d
    strh    r4, [r3]
    mov     r4, #%(fxlo)d
    orr     r4, r4, #%(fxhi)d
    orr     r4, r4, #%(fa1)d
    strh    r4, [r3, #2]
    mov     r4, #%(ftile)d
    strh    r4, [r3, #4]
    add     r2, r2, #1
    cmp     r2, #%(nfill)d
    blo     4b
5:
    @ second filler group: 64-wide non-affine at x=0, y=0
    mov     r2, #%(nfill)d
    cmp     r2, #%(nend)d
    bhs     55f
54: add     r3, r0, r2, lsl #3
    mov     r4, #%(marky)d
    strh    r4, [r3]
    mov     r4, #0xC000
    strh    r4, [r3, #2]
    mov     r4, #0
    strh    r4, [r3, #4]
    add     r2, r2, #1
    cmp     r2, #%(nend)d
    blo     54b
55:
    @ marker sprites: 8x8 opaque at x = 8*k, y = 0
    mov     r2, #0
6:  add     r5, r2, #%(nend)d
    add     r3, r0, r5, lsl #3
    mov     r4, #%(marky)d
    strh    r4, [r3]
    mov     r4, r2, lsl #3
    strh    r4, [r3, #2]
    mov     r4, #0x100             @ tile 256
    strh    r4, [r3, #4]
    add     r2, r2, #1
    cmp     r2, #%(nmark)d
    blo     6b
    @ hide the rest
    add     r2, r2, #%(nend)d
7:  add     r3, r0, r2, lsl #3
    mov     r4, #0x200
    strh    r4, [r3]
    mov     r4, #0
    strh    r4, [r3, #2]
    add     r2, r2, #1
    cmp     r2, #128
    blo     7b
    mov     r1, #0x1000
    orr     r1, r1, #0x40          @ 1D mapping
    orr     r1, r1, #%(hbfree)d
    orr     r1, r1, #%(dispextra_lo)d
    orr     r1, r1, #%(dispextra_hi)d
    strh    r1, [r12]
    mov     r1, #0
    strh    r1, [r12, #0x4C]
99: b       99b
'''

src = TMPL % dict(
    nfill=nfill,
    nend=nfill + nfill2,
    marky=mark_y & 0xFF,
    palo=pa & 0xFF,
    pahi=pa & 0xFF00,
    nmark=NMARK,
    fa0=(0x100 if fill_affine else 0) | (0x200 if fill_dbl else 0) | (fill_shape << 14),
    fy=fill_y & 0xFF,
    fa1=fill_size << 14,
    fxlo=fill_x & 0xFF,
    fxhi=fill_x & 0x100,
    hbfree=0x20 if hbfree else 0,
    dispextra_lo=disp_extra & 0xFF,
    dispextra_hi=disp_extra & 0xFF00,
    ftile=0x100 if opaque else 0,
)
open('/task/probe/objbud_cfg.s', 'w').write(src)
