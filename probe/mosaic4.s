@ Affine (mode 2) mosaic probe: 8bpp tiles encode the source row, so the frame
@ shows which source line each mosaic block sampled while the affine reference
@ accumulates PD per scanline.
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
    @ tiles: tile t byte(py*8+px) = (t*8+py) & 0xFF
    mov     r0, #0x06000000
    mov     r3, #0
2:  mov     r4, #0
3:  mov     r5, #0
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
    @ affine map at 0x06004000 (16x16 bytes): entry = my & 15
    mov     r0, #0x06000000
    orr     r0, r0, #0x4000
    mov     r4, #0
5:  and     r7, r4, #15
    mov     r5, #0
6:  strb    r7, [r0], #1
    add     r5, r5, #1
    cmp     r5, #16
    blo     6b
    add     r4, r4, #1
    cmp     r4, #16
    blo     5b
    @ BG2CNT: charbase 0, mapbase block 8, size 0, wrap, mosaic
    mov     r1, #0x40              @ mosaic
    orr     r1, r1, #0x0800        @ map base block 8
    orr     r1, r1, #0x2000        @ wrap
    strh    r1, [r12, #0xC]
    mov     r1, #0x400
    orr     r1, r1, #2             @ mode 2, BG2 on
    strh    r1, [r12]
    @ affine: PA = 1.0, PB = 0, PC = 0, PD = 1.5
    mov     r1, #0x100
    strh    r1, [r12, #0x20]
    mov     r1, #0
    strh    r1, [r12, #0x22]
    strh    r1, [r12, #0x24]
    mov     r1, #0x180
    strh    r1, [r12, #0x26]
    mov     r1, #0
    str     r1, [r12, #0x28]
    str     r1, [r12, #0x2C]

    mov     r10, #0
loop:
1:  ldrh    r1, [r12, #6]
    cmp     r1, #161
    bne     1b
    and     r2, r10, #7
    mov     r2, r2, lsl #2
    adr     r3, ptab
    ldrh    r1, [r3, r2]
    strh    r1, [r12, #0x4C]       @ MOSAIC
    add     r2, r2, #2
    ldrh    r1, [r3, r2]
    strh    r1, [r12, #0x26]       @ PD
    add     r10, r10, #1
2:  ldrh    r1, [r12, #6]
    cmp     r1, #0
    bne     2b
    b       loop
    .align 2
ptab:
    .hword  0x0000, 0x0100
    .hword  0x0030, 0x0100
    .hword  0x0030, 0x0180
    .hword  0x0070, 0x0180
    .hword  0x00F0, 0x0080
    .hword  0x0033, 0x0140
    .hword  0x0011, 0x0100
    .hword  0x0055, 0x0200
