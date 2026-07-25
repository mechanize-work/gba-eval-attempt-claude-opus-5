#!/usr/bin/env python3
"""Generate a single-configuration mosaic probe.

The background encodes the source x coordinate in the palette index (via the
4bpp palette bank or the 8bpp index), so the rendered frame decodes directly to
"which source pixel did this output pixel come from".

usage: genmos.py <bpp> <mosaic_hex> <hofs> [bg]
"""
import sys

bpp = int(sys.argv[1])
mos = int(sys.argv[2], 16)
hofs = int(sys.argv[3])
bg = int(sys.argv[4]) if len(sys.argv) > 4 else 0
ydep = int(sys.argv[6]) if len(sys.argv) > 6 else 0
flip = int(sys.argv[5]) if len(sys.argv) > 5 else 0

cnt_off = 8 + bg * 2
hofs_off = 0x10 + bg * 4
dispcnt = 0x0100 << bg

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
    mov     r0, #0x05000000
    mov     r2, #0
1:  strh    r2, [r0], #2
    add     r2, r2, #1
    cmp     r2, #256
    blo     1b
%(tiles)s
%(map)s
    mov     r1, #0x40              @ mosaic
    orr     r1, r1, #0x0800        @ map base block 8
%(bppbit)s
    strh    r1, [r12, #%(cnt_off)d]
    mov     r1, #%(dispcnt)d
    strh    r1, [r12]
    mov     r1, #%(mos)d
    strh    r1, [r12, #0x4C]
    mov     r1, #%(hofs_lo)d
    orr     r1, r1, #%(hofs_hi)d
    strh    r1, [r12, #%(hofs_off)d]
9:  b       9b
'''

TILES4 = r'''
    @ 4bpp tiles: nibble(px) = px (halfword writes; VRAM ignores byte writes)
    mov     r0, #0x06000000
    mov     r3, #0
2:  mov     r4, #0
3:  mov     r6, #0x3200
    orr     r6, r6, #0x10
    strh    r6, [r0], #2
    mov     r6, #0x7600
    orr     r6, r6, #0x54
    strh    r6, [r0], #2
    add     r4, r4, #1
    cmp     r4, #8
    blo     3b
    add     r3, r3, #1
    cmp     r3, #32
    blo     2b
'''

TILES8 = r'''
    @ 8bpp tiles: tile t byte(px) = (t*8 + px) & 0xFF, written as halfwords
    mov     r0, #0x06000000
    mov     r3, #0
2:  mov     r4, #0
3:  mov     r5, #0
4:  mov     r6, r3, lsl #3
    add     r6, r6, r5
    and     r6, r6, #0xFF
    add     r7, r6, #1
    and     r7, r7, #0xFF
    orr     r6, r6, r7, lsl #8
    strh    r6, [r0], #2
    add     r5, r5, #2
    cmp     r5, #8
    blo     4b
    add     r4, r4, #1
    cmp     r4, #8
    blo     3b
    add     r3, r3, #1
    cmp     r3, #32
    blo     2b
'''

# 4bpp: map entry = tile 0 with palette bank (mx & 15)
MAP4 = r'''
    mov     r0, #0x06000000
    orr     r0, r0, #0x4000
    mov     r4, #0
5:  mov     r5, #0
6:  add     r7, r5, r4, lsl #YDEP
    and     r7, r7, #15
    mov     r7, r7, lsl #12
    orr     r7, r7, #FLIPBIT
    strh    r7, [r0], #2
    add     r5, r5, #1
    cmp     r5, #32
    blo     6b
    add     r4, r4, #1
    cmp     r4, #32
    blo     5b
'''

# 8bpp: map entry = tile index mx
MAP8 = r'''
    mov     r0, #0x06000000
    orr     r0, r0, #0x4000
    mov     r4, #0
5:  mov     r5, #0
6:  mov     r7, r5
    orr     r7, r7, #FLIPBIT
    strh    r7, [r0], #2
    add     r5, r5, #1
    cmp     r5, #32
    blo     6b
    add     r4, r4, #1
    cmp     r4, #32
    blo     5b
'''

src = (TMPL % dict(
    tiles=TILES4 if bpp == 4 else TILES8,
    map=MAP4 if bpp == 4 else MAP8,
    bppbit='' if bpp == 4 else '    orr     r1, r1, #0x80',
    cnt_off=cnt_off,
    dispcnt=dispcnt,
    mos=mos,
    hofs_lo=hofs & 0xFF,
    hofs_hi=hofs & 0xFF00,
    hofs_off=hofs_off,
)).replace('FLIPBIT', str(0x400 if flip else 0)).replace('YDEP', str(ydep))
open('/task/probe/mos_cfg.s', 'w').write(src)
