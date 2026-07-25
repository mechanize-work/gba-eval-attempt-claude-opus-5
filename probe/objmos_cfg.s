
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
    @ byte(px, py) of tile (tx, ty) encodes the sprite-relative y
    mov     r0, #0x06000000
    orr     r0, r0, #0x10000
    mov     r3, #0                 @ ty
5:  mov     r4, #0                 @ tx
6:  mov     r5, #0                 @ py
7:  mov     r6, #0                 @ px, two at a time
8:  mov     r8, r3, lsl #3
    add     r8, r8, r5
    and     r8, r8, #0xFF
    mov     r9, r8
    orr     r8, r8, r9, lsl #8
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
    mov     r1, #5
    orr     r1, r1, #0x1000        @ mosaic
    orr     r1, r1, #0x2000        @ 8bpp
    strh    r1, [r0]
    mov     r1, #0
    orr     r1, r1, #0
    orr     r1, r1, #0xC000        @ size 3 (64x64 with shape 0)
    orr     r1, r1, #8192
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
    mov     r1, #0
    orr     r1, r1, #28672
    strh    r1, [r12, #0x4C]
99: b       99b
