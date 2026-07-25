@ THUMB timing probe.
.arm
.section .text
.global _start
_start:
    b       main
    .space  0xBC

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
    str     r5, [r11], #4
    add     r12, r12, #1
.endm

main:
    mov     sp, #0x03000000
    orr     sp, sp, #0x7F00
    mov     r0, #0x04000000
    mov     r1, #0x400
    orr     r1, r1, #3
    strh    r1, [r0]

    mov     r1, #0x06000000
    mov     r2, #0
    mov     r3, #0x4B00
1:  str     r2, [r1], #4
    subs    r3, r3, #1
    bne     1b

    mov     r11, #0x02000000
    orr     r11, r11, #0x8000
    mov     r12, #0
    mov     r4, #0x04000000
    orr     r4, r4, #0x100

    mov     r0, #0x04000000
    orr     r0, r0, #0x200
    orr     r0, r0, #4
    mov     r1, #0
    strh    r1, [r0]              @ WAITCNT = 0

    @ t0: overhead
    TSTART
    TEND

    @ enter thumb for measurements
    add     r0, pc, #1
    bx      r0
.thumb

    @ t1: 64 thumb nop
    bl      tstart
    .rept 64
    mov     r0, r0
    .endr
    bl      tend

    @ t2: 64 thumb ldr from IWRAM
    mov     r6, #0x03
    lsl     r6, r6, #24
    add     r6, #0x40
    bl      tstart
    .rept 64
    ldr     r0, [r6]
    .endr
    bl      tend

    @ t3: 64 thumb str to IWRAM
    bl      tstart
    .rept 64
    str     r0, [r6]
    .endr
    bl      tend

    @ t4: 64 thumb str to EWRAM
    mov     r6, #0x02
    lsl     r6, r6, #24
    add     r6, #0x40
    bl      tstart
    .rept 64
    str     r0, [r6]
    .endr
    bl      tend

    @ t5: 64 thumb taken branch
    bl      tstart
    .rept 64
    b       .+4
    .endr
    bl      tend

    @ t6: 64 thumb ldrh from IWRAM
    mov     r6, #0x03
    lsl     r6, r6, #24
    add     r6, #0x40
    bl      tstart
    .rept 64
    ldrh    r0, [r6]
    .endr
    bl      tend

    @ t7: anguna-style clear loop, 64 iterations
    mov     r6, #0x02
    lsl     r6, r6, #24
    mov     r7, #64
    mov     r2, #0
    bl      tstart
2:  stmia   r6!, {r2}
    sub     r7, #1
    bne     2b
    bl      tend

    @ t8: 64 thumb lsl (register) - internal cycle
    bl      tstart
    .rept 64
    lsl     r0, r1
    .endr
    bl      tend

    @ t9: 64 thumb ldr from ROM
    mov     r6, #0x08
    lsl     r6, r6, #24
    bl      tstart
    .rept 64
    ldr     r0, [r6]
    .endr
    bl      tend

    @ t10: push/pop pairs
    bl      tstart
    .rept 32
    push    {r0-r3}
    pop     {r0-r3}
    .endr
    bl      tend

    @ t11: 64 thumb bl+bx pairs (function call overhead)
    bl      tstart
    .rept 32
    bl      nullfn
    .endr
    bl      tend

    @ back to ARM and render
    ldr     r0, =armback
    bx      r0

nullfn:
    bx      lr

tstart:
    mov     r1, #0
    strh    r1, [r4, #2]
    strh    r1, [r4]
    mov     r1, #0x80
    strh    r1, [r4, #2]
    bx      lr

tend:
    ldrh    r5, [r4]
    mov     r1, #0
    strh    r1, [r4, #2]
    mov     r3, r11
    str     r5, [r3]
    add     r3, #4
    mov     r11, r3
    mov     r3, r12
    add     r3, #1
    mov     r12, r3
    bx      lr

    .align 2
    .ltorg
.arm
armback:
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
