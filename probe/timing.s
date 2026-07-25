@ Timing probe ROM. No literal pools (constants built with mov/orr) so that
@ straight-line code is never interrupted by data.
@ Results: 32 black/white pixels per row in mode 3, one row per measurement.

.arm
.section .text
.global _start
_start:
    b       main
    .space  0xBC          @ header area (overwritten by build script)

@ ---- macros ----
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

.macro WAIT val
    mov     r0, #0x04000000
    orr     r0, r0, #0x200
    orr     r0, r0, #4
    mov     r1, #(\val & 0xFF00)
    orr     r1, r1, #(\val & 0xFF)
    strh    r1, [r0]
.endm

main:
    mov     sp, #0x03000000
    orr     sp, sp, #0x7F00
    mov     r0, #0x04000000
    mov     r1, #0x400
    orr     r1, r1, #3
    strh    r1, [r0]              @ DISPCNT = mode3 + BG2

    @ clear VRAM
    mov     r1, #0x06000000
    mov     r2, #0
    mov     r3, #0x4B00           @ 19200 words
1:  str     r2, [r1], #4
    subs    r3, r3, #1
    bne     1b

    mov     r11, #0x02000000      @ results pointer
    mov     r12, #0               @ result count
    mov     r4, #0x04000000
    orr     r4, r4, #0x100        @ timer 0 base

    WAIT 0

    @ t0: overhead
    TSTART
    TEND

    @ t1: 64 ARM nop from ROM
    TSTART
    .rept 64
    mov     r0, r0
    .endr
    TEND

    @ t2: 64 ARM ldr from EWRAM
    mov     r6, #0x02000000
    orr     r6, r6, #0x100
    TSTART
    .rept 64
    ldr     r0, [r6]
    .endr
    TEND

    @ t3: 64 ARM str to EWRAM
    TSTART
    .rept 64
    str     r0, [r6]
    .endr
    TEND

    @ t4: 64 ARM ldr from IWRAM
    mov     r6, #0x03000000
    orr     r6, r6, #0x100
    TSTART
    .rept 64
    ldr     r0, [r6]
    .endr
    TEND

    @ t5: 64 ARM str to IWRAM
    TSTART
    .rept 64
    str     r0, [r6]
    .endr
    TEND

    @ t6: 64 taken branches
    TSTART
    .rept 64
    b       .+4
    .endr
    TEND

    @ t7: 64 ARM mul (small operand)
    mov     r7, #0x100
    TSTART
    .rept 64
    mul     r0, r7, r7
    .endr
    TEND

    @ t8: 64 ldr from ROM
    mov     r6, #0x08000000
    TSTART
    .rept 64
    ldr     r0, [r6]
    .endr
    TEND

    @ t9: 64 ARM nop, WAITCNT=0x4317 (prefetch on, ws0 3/1)
    WAIT 0x4317
    TSTART
    .rept 64
    mov     r0, r0
    .endr
    TEND

    @ t10: 64 taken branches, prefetch on
    TSTART
    .rept 64
    b       .+4
    .endr
    TEND

    @ t11: 64 str to EWRAM, prefetch on
    mov     r6, #0x02000000
    orr     r6, r6, #0x100
    TSTART
    .rept 64
    str     r0, [r6]
    .endr
    TEND

    @ t12: store/sub/branch loop x64, WAITCNT=0
    WAIT 0
    mov     r6, #0x02000000
    orr     r6, r6, #0x100
    mov     r7, #64
    TSTART
2:  str     r0, [r6]
    subs    r7, r7, #1
    bne     2b
    TEND

    @ t13: same, prefetch on
    WAIT 0x4317
    mov     r6, #0x02000000
    orr     r6, r6, #0x100
    mov     r7, #64
    TSTART
3:  str     r0, [r6]
    subs    r7, r7, #1
    bne     3b
    TEND

    @ t14: 64 nops executed from IWRAM
    WAIT 0
    adr     r1, iwram_code
    mov     r2, #0x03000000
    orr     r2, r2, #0x200
    mov     r3, #0
4:  ldr     r5, [r1, r3]
    str     r5, [r2, r3]
    add     r3, r3, #4
    cmp     r3, #0x110
    blo     4b
    mov     r6, #0x03000000
    orr     r6, r6, #0x200
    TSTART
    mov     lr, pc
    bx      r6
    TEND

    @ t15: 64 ldrh from PRAM
    mov     r6, #0x05000000
    TSTART
    .rept 64
    ldrh    r0, [r6]
    .endr
    TEND

    @ t16: 64 ldrh from VRAM
    mov     r6, #0x06000000
    TSTART
    .rept 64
    ldrh    r0, [r6]
    .endr
    TEND

    @ t17: 64 ldr (32-bit) from VRAM
    TSTART
    .rept 64
    ldr     r0, [r6]
    .endr
    TEND

    @ t18: 64 ldrh from ROM
    mov     r6, #0x08000000
    TSTART
    .rept 64
    ldrh    r0, [r6]
    .endr
    TEND

    @ t19: ldmia r6,{r0-r7} x8 from IWRAM
    mov     r6, #0x03000000
    orr     r6, r6, #0x100
    TSTART
    .rept 8
    ldmia   r6, {r0-r7}
    .endr
    TEND

    @ t20: 64 ARM nop from ROM, WAITCNT=0x0000 but region 0x0A (ws1)
    WAIT 0
    TSTART
    .rept 64
    mov     r0, r0
    .endr
    TEND

    @ t21: thumb nops from ROM (64)
    TSTART
    add     r0, pc, #1
    bx      r0
    .thumb
    .rept 64
    mov     r0, r0
    .endr
    bx      pc
    nop
    .arm
    TEND

    @ t22: 64 str to VRAM
    mov     r6, #0x06000000
    TSTART
    .rept 64
    str     r0, [r6]
    .endr
    TEND

    @ t23: 64 strh to PRAM
    mov     r6, #0x05000000
    TSTART
    .rept 64
    strh    r0, [r6]
    .endr
    TEND

    b       render

iwram_code:
    .rept 64
    mov     r0, r0
    .endr
    bx      lr
    .space 12

render:
    mov     r11, #0x02000000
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
