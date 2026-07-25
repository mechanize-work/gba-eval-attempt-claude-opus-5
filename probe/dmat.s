.arm
.section .text
.global _start
_start:
    b       main
    .space  0xBC
main:
    mov     sp, #0x03000000
    orr     sp, sp, #0x7F00
    mov     r0, #0x04000000
    mov     r1, #0x400
    orr     r1, r1, #3
    strh    r1, [r0]
    mov     r11, #0x02000000
    orr     r11, r11, #0x8000
    mov     r12, #0
    mov     r4, #0x04000000
    orr     r4, r4, #0x100
.macro REC reg
    str     \reg, [r11], #4
    add     r12, r12, #1
.endm
.macro TSTART
    mov     r1, #0
    strh    r1, [r4, #2]
    strh    r1, [r4]
    mov     r1, #0x80
    strh    r1, [r4, #2]
.endm
.macro TEND
    ldrh    r5, [r4]
    mov     r1, #0
    strh    r1, [r4, #2]
    REC     r5
.endm
    @ fill source in EWRAM with a pattern
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r2, #0xAB
    orr     r2, r2, #0xCD00
    str     r2, [r6]
    mov     r2, #0
    str     r2, [r7]
    @ dma3 32 words ewram->iwram, 32bit
    mov     r0, #0x04000000
    orr     r0, r0, #0xD4
    mov     r2, #0x80000000
    orr     r2, r2, #0x04000000
    orr     r2, r2, #32
    str     r6, [r0]
    str     r7, [r0, #4]
    TSTART
    str     r2, [r0, #8]
    TEND
    ldr     r2, [r7]
    REC     r2
    @ again, with the timer stopped after 2 nops
    mov     r2, #0
    str     r2, [r7]
    str     r6, [r0]
    str     r7, [r0, #4]
    mov     r2, #0x80000000
    orr     r2, r2, #0x04000000
    orr     r2, r2, #160
    TSTART
    str     r2, [r0, #8]
    mov     r0, r0
    mov     r0, r0
    TEND
    ldr     r2, [r7]
    REC     r2
    @ dma0 (0xB0) 32 words iwram->iwram
    mov     r0, #0x04000000
    orr     r0, r0, #0xB0
    mov     r8, #0x03000000
    orr     r8, r8, #0x2000
    mov     r2, #0x80000000
    orr     r2, r2, #0x04000000
    orr     r2, r2, #32
    str     r7, [r0]
    str     r8, [r0, #4]
    TSTART
    str     r2, [r0, #8]
    TEND
    ldr     r2, [r8]
    REC     r2
    b       render
render:
    mov     r11, #0x02000000
    orr     r11, r11, #0x8000
    mov     r9, #0x06000000
    mov     r8, #0
rloop:
    cmp     r8, r12
    bge     rdone
    ldr     r5, [r11], #4
    mov     r7, #0
    mov     r2, #240
    mul     r3, r2, r8
    add     r3, r9, r3, lsl #1
bloop:
    mov     r0, r5, lsr r7
    tst     r0, #1
    mov     r1, #0
    movne   r1, #0x7F00
    orrne   r1, r1, #0xFF
    strh    r1, [r3], #2
    add     r7, r7, #1
    cmp     r7, #32
    blt     bloop
    add     r8, r8, #1
    b       rloop
rdone:
9:  b       9b
