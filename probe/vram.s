@ VRAM/PRAM/OAM access contention probe: same access pattern measured during
@ vblank, during an active scanline, and with the display forced blank.

.arm
.section .text
.global _start
_start:
    b       main
    .space  0xBC

.macro TSTART
    mov     r1, #0
    strh    r1, [r10, #2]
    strh    r1, [r10]
    mov     r1, #0x80
    strh    r1, [r10, #2]
.endm

.macro TEND
    ldrh    r5, [r10]
    mov     r1, #0
    strh    r1, [r10, #2]
    str     r5, [r11], #4
    add     r12, r12, #1
.endm

@ wait until VCOUNT == \v
.macro WAITV v
    mov     r0, #0x04000000
7:  ldrh    r1, [r0, #6]
    cmp     r1, #\v
    bne     7b
.endm

main:
    mov     sp, #0x03000000
    orr     sp, sp, #0x7F00
    mov     r0, #0x04000000
    mov     r1, #0x400
    orr     r1, r1, #3
    strh    r1, [r0]              @ mode 3, BG2 on

    mov     r1, #0x06000000
    mov     r2, #0x0F00
    orr     r2, r2, #0x0F
    mov     r3, #0x4B00
1:  strh    r2, [r1], #2
    subs    r3, r3, #1
    bne     1b

    mov     r11, #0x02000000
    orr     r11, r11, #0x8000
    mov     r12, #0
    mov     r10, #0x04000000
    orr     r10, r10, #0x100

    @ t0: 64 ldrh VRAM during vblank (line 180)
    WAITV 180
    mov     r6, #0x06000000
    TSTART
    .rept 64
    ldrh    r0, [r6]
    .endr
    TEND

    @ t1: 64 ldrh VRAM during visible (line 40)
    WAITV 40
    mov     r6, #0x06000000
    TSTART
    .rept 64
    ldrh    r0, [r6]
    .endr
    TEND

    @ t2: 64 ldr VRAM during vblank
    WAITV 182
    mov     r6, #0x06000000
    TSTART
    .rept 64
    ldr     r0, [r6]
    .endr
    TEND

    @ t3: 64 ldr VRAM during visible
    WAITV 42
    mov     r6, #0x06000000
    TSTART
    .rept 64
    ldr     r0, [r6]
    .endr
    TEND

    @ t4: 64 strh VRAM during visible
    WAITV 44
    mov     r6, #0x06000000
    TSTART
    .rept 64
    strh    r0, [r6]
    .endr
    TEND

    @ t5: 64 ldrh PRAM during visible
    WAITV 46
    mov     r6, #0x05000000
    TSTART
    .rept 64
    ldrh    r0, [r6]
    .endr
    TEND

    @ t6: 64 ldrh OAM during visible
    WAITV 48
    mov     r6, #0x07000000
    TSTART
    .rept 64
    ldrh    r0, [r6]
    .endr
    TEND

    @ t7: 64 ldr VRAM visible with forced blank
    mov     r0, #0x04000000
    mov     r1, #0x80
    strh    r1, [r0]
    WAITV 50
    mov     r6, #0x06000000
    TSTART
    .rept 64
    ldr     r0, [r6]
    .endr
    TEND
    mov     r0, #0x04000000
    mov     r1, #0x400
    orr     r1, r1, #3
    strh    r1, [r0]

    @ t8: 64 ldr VRAM visible, BG2 disabled (mode 0, nothing enabled)
    mov     r1, #0
    strh    r1, [r0]
    WAITV 52
    mov     r6, #0x06000000
    TSTART
    .rept 64
    ldr     r0, [r6]
    .endr
    TEND
    mov     r0, #0x04000000
    mov     r1, #0x400
    orr     r1, r1, #3
    strh    r1, [r0]

    @ t9: 64 ldr from EWRAM during visible (control: should not contend)
    WAITV 54
    mov     r6, #0x02000000
    TSTART
    .rept 64
    ldr     r0, [r6]
    .endr
    TEND

    @ t10: 64 ldr VRAM visible in mode 0 with all BGs+OBJ on
    mov     r0, #0x04000000
    mov     r1, #0x1F
    mov     r1, r1, lsl #8
    orr     r1, r1, #0x40
    strh    r1, [r0]              @ mode 0, bg0-3 + obj
    WAITV 56
    mov     r6, #0x06000000
    TSTART
    .rept 64
    ldr     r0, [r6]
    .endr
    TEND
    mov     r1, #0x400
    orr     r1, r1, #3
    strh    r1, [r0]

    b       render

render:
    mov     r11, #0x02000000
    orr     r11, r11, #0x8000
    mov     r9, #0x06000000
    mov     r8, #0
    mov     r0, #0x04000000
    mov     r1, #0x400
    orr     r1, r1, #3
    strh    r1, [r0]
    @ clear
    mov     r1, #0x06000000
    mov     r2, #0
    mov     r3, #0x4B00
5:  strh    r2, [r1], #2
    subs    r3, r3, #1
    bne     5b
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
