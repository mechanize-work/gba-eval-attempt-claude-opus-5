@ Mode 3 mosaic mapping probe: every source pixel encodes its own coordinates,
@ so the rendered frame reveals exactly which pixel the mosaic block sampled.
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
    mov     r1, #0x400
    orr     r1, r1, #3             @ mode 3, BG2 on
    strh    r1, [r12]
    mov     r1, #0x40              @ BG2CNT: mosaic enabled
    strh    r1, [r12, #0xC]
    @ fill VRAM: colour = x | ((y & 0x7F) << 8)
    mov     r0, #0x06000000
    mov     r3, #0                 @ y
yloop:
    mov     r2, #0                 @ x
    and     r4, r3, #0x7F
    mov     r4, r4, lsl #8
xloop:
    orr     r5, r4, r2
    strh    r5, [r0], #2
    add     r2, r2, #1
    cmp     r2, #240
    blo     xloop
    add     r3, r3, #1
    cmp     r3, #160
    blo     yloop

    mov     r10, #0                @ frame counter
loop:
    @ wait for vblank
1:  ldrh    r1, [r12, #6]
    cmp     r1, #161
    bne     1b
    @ MOSAIC value from the table
    and     r2, r10, #7
    add     r3, pc, #20
    mov     r2, r2, lsl #1
    ldrh    r1, [r3, r2]
    strh    r1, [r12, #0x4C]
    add     r10, r10, #1
    @ wait for the next frame to start so the value is stable for a full frame
2:  ldrh    r1, [r12, #6]
    cmp     r1, #0
    bne     2b
    b       loop
mtab:
    .hword  0x0000, 0x0003, 0x0030, 0x0033
    .hword  0x00FF, 0x0011, 0x0055, 0x0071
