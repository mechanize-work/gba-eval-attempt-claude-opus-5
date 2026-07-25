@ Precise PPU edge timing probe. Poll loops run from IWRAM (8 cycle granularity).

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

    mov     r1, #0x06000000
    mov     r2, #0
    mov     r3, #0x4B00
1:  str     r2, [r1], #4
    subs    r3, r3, #1
    bne     1b

    @ copy poll routines to IWRAM at 0x03001000
    adr     r1, iwram_start
    mov     r2, #0x03000000
    orr     r2, r2, #0x1000
    mov     r3, #0
2:  ldr     r5, [r1, r3]
    str     r5, [r2, r3]
    add     r3, r3, #4
    cmp     r3, #0x100
    blo     2b

    mov     r11, #0x02000000
    orr     r11, r11, #0x8000
    mov     r12, #0
    mov     r6, #0x04000000
    orr     r6, r6, #0x100        @ timer base
    mov     r4, #0x04000000       @ io base
    mov     r10, #0x03000000
    orr     r10, r10, #0x1000     @ wait_io in IWRAM

    mov     r1, #0
    strh    r1, [r4, #4]          @ DISPSTAT = 0

@ macro-ish: wait until (halfword at r0 & r1) == r2, then timer -> r5
.macro WAIT addr, mask, val
    mov     r0, \addr
    mov     r1, \mask
    mov     r2, \val
    mov     lr, pc
    bx      r10
.endm

    @ ---- test 0: line length: VCOUNT 0 -> start timer -> VCOUNT 1
    mov     r0, r4
    add     r0, r0, #6
    mov     r1, #0xFF
    mov     r2, #1
    mov     lr, pc
    bx      r10                   @ wait VCOUNT==1
    bl      tstart
    mov     r0, r4
    add     r0, r0, #6
    mov     r1, #0xFF
    mov     r2, #2
    mov     lr, pc
    bx      r10                   @ wait VCOUNT==2
    str     r5, [r11], #4
    add     r12, r12, #1

    @ ---- test 1: VCOUNT==1 -> hblank flag set
    mov     r0, r4
    add     r0, r0, #6
    mov     r1, #0xFF
    mov     r2, #3
    mov     lr, pc
    bx      r10
    bl      tstart
    mov     r0, r4
    add     r0, r0, #4
    mov     r1, #2
    mov     r2, #2
    mov     lr, pc
    bx      r10
    str     r5, [r11], #4
    add     r12, r12, #1

    @ ---- test 2: hblank set -> hblank clear
    bl      tstart
    mov     r0, r4
    add     r0, r0, #4
    mov     r1, #2
    mov     r2, #0
    mov     lr, pc
    bx      r10
    str     r5, [r11], #4
    add     r12, r12, #1

    @ ---- test 3: VCOUNT==158 -> vblank flag set
    mov     r0, r4
    add     r0, r0, #6
    mov     r1, #0xFF
    mov     r2, #158
    mov     lr, pc
    bx      r10
    bl      tstart
    mov     r0, r4
    add     r0, r0, #4
    mov     r1, #1
    mov     r2, #1
    mov     lr, pc
    bx      r10
    str     r5, [r11], #4
    add     r12, r12, #1

    @ ---- test 4: VCOUNT==158 -> VCOUNT==160
    mov     r0, r4
    add     r0, r0, #6
    mov     r1, #0xFF
    mov     r2, #157
    mov     lr, pc
    bx      r10
    bl      tstart
    mov     r0, r4
    add     r0, r0, #6
    mov     r1, #0xFF
    mov     r2, #160
    mov     lr, pc
    bx      r10
    str     r5, [r11], #4
    add     r12, r12, #1

    @ ---- test 5: VCOUNT==226 -> vblank flag clear
    mov     r0, r4
    add     r0, r0, #6
    mov     r1, #0xFF
    mov     r2, #226
    mov     lr, pc
    bx      r10
    bl      tstart
    mov     r0, r4
    add     r0, r0, #4
    mov     r1, #1
    mov     r2, #0
    mov     lr, pc
    bx      r10
    str     r5, [r11], #4
    add     r12, r12, #1

    @ ---- test 6: VCOUNT==10 -> vcount-match flag for line 12
    mov     r1, #0x0C
    mov     r1, r1, lsl #8
    strh    r1, [r4, #4]          @ LYC=12
    mov     r0, r4
    add     r0, r0, #6
    mov     r1, #0xFF
    mov     r2, #11
    mov     lr, pc
    bx      r10
    bl      tstart
    mov     r0, r4
    add     r0, r0, #4
    mov     r1, #4
    mov     r2, #4
    mov     lr, pc
    bx      r10
    str     r5, [r11], #4
    add     r12, r12, #1

    @ ---- test 7: full frame length: VCOUNT 0 -> next VCOUNT 0
    mov     r1, #0
    strh    r1, [r4, #4]
    mov     r0, r4
    add     r0, r0, #6
    mov     r1, #0xFF
    mov     r2, #0
    mov     lr, pc
    bx      r10
    bl      tstart
    mov     r0, r4
    add     r0, r0, #6
    mov     r1, #0xFF
    mov     r2, #100
    mov     lr, pc
    bx      r10
    str     r5, [r11], #4
    add     r12, r12, #1

    b       render

tstart:
    mov     r1, #0
    strh    r1, [r6, #2]
    strh    r1, [r6]
    mov     r1, #0x80
    strh    r1, [r6, #2]
    bx      lr

    .align 2
iwram_start:
    @ wait_io: r0=addr r1=mask r2=value ; r6=timer base ; returns r5
1:  ldrh    r3, [r0]
    and     r3, r3, r1
    cmp     r3, r2
    bne     1b
    ldrh    r5, [r6]
    bx      lr
    .space  0x100 - 24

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
