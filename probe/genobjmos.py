#!/usr/bin/env python3
"""Generate an OBJ mosaic probe.

A single 64x64 8bpp sprite whose tile data encodes the sprite-relative x (or y)
coordinate in the palette index, so the rendered frame decodes to "which source
pixel did this output pixel come from".

usage: genobjmos.py <mosaic_hex> <xpos> <ypos> [axis]   axis: x (default) or y
"""
import sys

mos = int(sys.argv[1], 16)
xpos = int(sys.argv[2])
ypos = int(sys.argv[3])
axis = sys.argv[4] if len(sys.argv) > 4 else 'x'
flip = int(sys.argv[5]) if len(sys.argv) > 5 else 0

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
    @ obj palette: colour[i] = i
    mov     r0, #0x05000000
    orr     r0, r0, #0x200
    mov     r2, #0
1:  strh    r2, [r0], #2
    add     r2, r2, #1
    cmp     r2, #256
    blo     1b
    @ obj tiles at 0x06010000, 1D mapping: tile index t = ty*8 + tx
    @ byte(px, py) of tile (tx, ty) encodes the sprite-relative %(axis)s
    mov     r0, #0x06000000
    orr     r0, r0, #0x10000
    mov     r3, #0                 @ ty
5:  mov     r4, #0                 @ tx
6:  mov     r5, #0                 @ py
7:  mov     r6, #0                 @ px, two at a time
8:  %(enc)s
    strh    r8, [r0], #2
    add     r6, r6, #2
    cmp     r6, #8
    blo     8b
    add     r5, r5, #1
    cmp     r5, #8
    blo     7b
    add     r4, r4, #1
    cmp     r4, #8
    blo     6b
    add     r3, r3, #1
    cmp     r3, #8
    blo     5b
    @ OAM: sprite 0, 64x64, 8bpp, mosaic
    mov     r0, #0x07000000
    mov     r1, #%(ypos)d
    orr     r1, r1, #0x1000        @ mosaic
    orr     r1, r1, #0x2000        @ 8bpp
    strh    r1, [r0]
    mov     r1, #%(xlo)d
    orr     r1, r1, #%(xhi)d
    orr     r1, r1, #0xC000        @ size 3 (64x64 with shape 0)
    orr     r1, r1, #%(flipbits)d
    strh    r1, [r0, #2]
    mov     r1, #0
    strh    r1, [r0, #4]
    @ hide the other sprites
    mov     r2, #1
9:  add     r1, r0, r2, lsl #3
    mov     r5, #0x200             @ double-size/affine off, y offscreen
    strh    r5, [r1]
    mov     r5, #0
    strh    r5, [r1, #2]
    add     r2, r2, #1
    cmp     r2, #128
    blo     9b
    mov     r1, #0x1000
    orr     r1, r1, #0x40          @ OBJ on, 1D mapping, mode 0
    strh    r1, [r12]
    mov     r1, #%(moslo)d
    orr     r1, r1, #%(moshi)d
    strh    r1, [r12, #0x4C]
99: b       99b
'''

ENC_X = r'''mov     r8, r4, lsl #3
    add     r8, r8, r6
    and     r8, r8, #0xFF
    add     r9, r8, #1
    and     r9, r9, #0xFF
    orr     r8, r8, r9, lsl #8'''

ENC_Y = r'''mov     r8, r3, lsl #3
    add     r8, r8, r5
    and     r8, r8, #0xFF
    mov     r9, r8
    orr     r8, r8, r9, lsl #8'''

src = TMPL % dict(
    axis=axis,
    enc=ENC_X if axis == 'x' else ENC_Y,
    ypos=ypos,
    xlo=xpos & 0xFF,
    xhi=xpos & 0x100,
    moslo=mos & 0xFF,
    moshi=mos & 0xFF00,
    flipbits=(0x1000 if flip & 1 else 0) | (0x2000 if flip & 2 else 0),
)
open('/task/probe/objmos_cfg.s', 'w').write(src)
