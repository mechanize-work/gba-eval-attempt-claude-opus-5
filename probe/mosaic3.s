@ Text-mode (mode 0) mosaic probe. 8bpp tiles encode the source x coordinate in
@ the palette index, so the rendered frame shows which source pixel each mosaic
@ block sampled, for a sweep of scroll offsets and mosaic sizes.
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
    @ palette: colour[i] = i
    mov     r0, #0x05000000
    mov     r2, #0
1:  strh    r2, [r0], #2
    add     r2, r2, #1
    cmp     r2, #256
    blo     1b
    @ tiles at 0x06000000: tile t byte(py*8+px) = (t*8+px) & 0xFF
    mov     r0, #0x06000000
    mov     r3, #0                 @ t
2:  mov     r4, #0                 @ py
3:  mov     r5, #0                 @ px
4:  mov     r6, r3, lsl #3
    add     r6, r6, r4
    and     r6, r6, #0xFF
    strb    r6, [r0], #1
    add     r5, r5, #1
    cmp     r5, #8
    blo     4b
    add     r4, r4, #1
    cmp     r4, #8
    blo     3b
    add     r3, r3, #1
    cmp     r3, #32
    blo     2b
    @ map at 0x06004000: entry(my*32+mx) = mx
    mov     r0, #0x06000000
    orr     r0, r0, #0x4000
    mov     r4, #0                 @ my
5:  and     r7, r4, #31
    mov     r5, #0                 @ mx
6:  strh    r7, [r0], #2
    add     r5, r5, #1
    cmp     r5, #32
    blo     6b
    add     r4, r4, #1
    cmp     r4, #32
    blo     5b
    @ BG0CNT: 8bpp, screenblock 8, mosaic
    mov     r1, #0x80              @ 8bpp
    orr     r1, r1, #0x40          @ mosaic
    orr     r1, r1, #0x0800        @ map base = block 8 (0x4000)
    strh    r1, [r12, #8]
    mov     r1, #0x100
    orr     r1, r1, #0             @ mode 0, BG0 on
    strh    r1, [r12]

    mov     r10, #0                @ frame counter
loop:
1:  ldrh    r1, [r12, #6]
    cmp     r1, #161
    bne     1b
    and     r2, r10, #15
    mov     r2, r2, lsl #2
    adr     r3, ptab
    ldrh    r1, [r3, r2]           @ mosaic
    strh    r1, [r12, #0x4C]
    add     r2, r2, #2
    ldrh    r1, [r3, r2]           @ vofs
    strh    r1, [r12, #0x12]
    add     r10, r10, #1
2:  ldrh    r1, [r12, #6]
    cmp     r1, #0
    bne     2b
    b       loop
    .align 2
ptab:
    .hword  0x0000, 0
    .hword  0x0030, 0
    .hword  0x0030, 1
    .hword  0x0030, 2
    .hword  0x0030, 3
    .hword  0x0030, 5
    .hword  0x0070, 0
    .hword  0x0070, 3
    .hword  0x0070, 7
    .hword  0x0020, 1
    .hword  0x0050, 4
    .hword  0x00F0, 9
    .hword  0x0033, 6
    .hword  0x0044, 13
    .hword  0x000F, 2
    .hword  0x0088, 17
