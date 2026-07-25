@ 4bpp text-mode mosaic probe on BG3. Tiles encode the pixel column, the map's
@ palette bank encodes the tile column, so the frame decodes to source x mod 128.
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
    @ 4bpp tiles at 0x06000000: nibble(px) = px, 32 bytes per tile
    mov     r0, #0x06000000
    mov     r3, #0
2:  mov     r4, #0                 @ py
3:  mov     r5, #0                 @ byte index 0..3
4:  mov     r6, r5, lsl #1         @ px even
    add     r7, r6, #1
    and     r6, r6, #0xF
    and     r7, r7, #0xF
    orr     r6, r6, r7, lsl #4
    strb    r6, [r0], #1
    add     r5, r5, #1
    cmp     r5, #4
    blo     4b
    add     r4, r4, #1
    cmp     r4, #8
    blo     3b
    add     r3, r3, #1
    cmp     r3, #32
    blo     2b
    @ map at 0x06004000: entry(my*32+mx) = 0 | (mx & 15) << 12
    mov     r0, #0x06000000
    orr     r0, r0, #0x4000
    mov     r4, #0
5:  mov     r5, #0
6:  and     r7, r5, #15
    mov     r7, r7, lsl #12
    strh    r7, [r0], #2
    add     r5, r5, #1
    cmp     r5, #32
    blo     6b
    add     r4, r4, #1
    cmp     r4, #32
    blo     5b
    @ BG3CNT: 4bpp, char base 0, map base block 8, size 0, mosaic
    mov     r1, #0x40
    orr     r1, r1, #0x0800
    strh    r1, [r12, #0xE]
    mov     r1, #0x800             @ mode 0, BG3 on
    strh    r1, [r12]

    mov     r10, #0
loop:
1:  ldrh    r1, [r12, #6]
    cmp     r1, #161
    bne     1b
    and     r2, r10, #15
    mov     r2, r2, lsl #2
    adr     r3, ptab
    ldrh    r1, [r3, r2]
    strh    r1, [r12, #0x4C]       @ MOSAIC
    add     r2, r2, #2
    ldrh    r1, [r3, r2]
    strh    r1, [r12, #0x1C]       @ BG3HOFS
    add     r10, r10, #1
2:  ldrh    r1, [r12, #6]
    cmp     r1, #0
    bne     2b
    b       loop
    .align 2
ptab:
    .hword  0x0007, 257
    .hword  0x0007, 1
    .hword  0x0007, 0
    .hword  0x0007, 8
    .hword  0x0003, 257
    .hword  0x0002, 3
    .hword  0x000F, 5
    .hword  0x0005, 511
    .hword  0x0001, 63
    .hword  0x0007, 259
    .hword  0x0009, 130
    .hword  0x000B, 7
    .hword  0x0004, 9
    .hword  0x0006, 15
    .hword  0x000D, 100
    .hword  0x000E, 200
