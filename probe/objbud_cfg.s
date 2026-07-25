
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
    mov     r1, #0
    orr     r1, r1, #256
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
    cmp     r2, #18
    bhs     5f
4:  add     r3, r0, r2, lsl #3
    mov     r4, #0
    orr     r4, r4, #0
    strh    r4, [r3]
    mov     r4, #0
    orr     r4, r4, #0
    orr     r4, r4, #49152
    strh    r4, [r3, #2]
    mov     r4, #256
    strh    r4, [r3, #4]
    add     r2, r2, #1
    cmp     r2, #18
    blo     4b
5:
    @ second filler group: 64-wide non-affine at x=0, y=0
    mov     r2, #18
    cmp     r2, #18
    bhs     55f
54: add     r3, r0, r2, lsl #3
    mov     r4, #0
    strh    r4, [r3]
    mov     r4, #0xC000
    strh    r4, [r3, #2]
    mov     r4, #0
    strh    r4, [r3, #4]
    add     r2, r2, #1
    cmp     r2, #18
    blo     54b
55:
    @ marker sprites: 8x8 opaque at x = 8*k, y = 0
    mov     r2, #0
6:  add     r5, r2, #18
    add     r3, r0, r5, lsl #3
    mov     r4, #0
    strh    r4, [r3]
    mov     r4, r2, lsl #3
    strh    r4, [r3, #2]
    mov     r4, #0x100             @ tile 256
    strh    r4, [r3, #4]
    add     r2, r2, #1
    cmp     r2, #30
    blo     6b
    @ hide the rest
    add     r2, r2, #18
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
    orr     r1, r1, #0
    orr     r1, r1, #0
    orr     r1, r1, #0
    strh    r1, [r12]
    mov     r1, #0
    strh    r1, [r12, #0x4C]
99: b       99b
