@ IRQ timing probe: measures the cycle offset (from a VCOUNT==0 poll) at which
@ vblank / hblank / vcount-match interrupts are taken.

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

    @ clear only the rows we render into (avoid perturbing timing)
    mov     r1, #0x06000000
    mov     r2, #0
    mov     r3, #0x240
1:  strh    r2, [r1], #2
    subs    r3, r3, #1
    bne     1b

    @ install IRQ handler pointer at 0x03007FFC
    mov     r1, #0x03000000
    orr     r1, r1, #0x7F00
    orr     r1, r1, #0xFC
    adr     r2, irq_handler
    str     r2, [r1]

    mov     r11, #0x02000000
    orr     r11, r11, #0x8000
    mov     r12, #0

    @ ---------------- test 0: vblank IRQ ----------------
    bl      run_vblank
    str     r5, [r11], #4
    add     r12, r12, #1

    @ ---------------- test 1: hblank IRQ ----------------
    bl      run_hblank
    str     r5, [r11], #4
    add     r12, r12, #1

    @ ---------------- test 2: vcount match (line 100) ----
    bl      run_vcount
    str     r5, [r11], #4
    add     r12, r12, #1

    @ ---------------- test 3: DISPSTAT vblank flag set time ----
    bl      run_flag_vb
    str     r5, [r11], #4
    add     r12, r12, #1

    @ ---------------- test 4: DISPSTAT hblank flag set time ----
    bl      run_flag_hb
    str     r5, [r11], #4
    add     r12, r12, #1

    @ ---------------- test 5: VCOUNT increment time ----
    bl      run_vcount_inc
    str     r5, [r11], #4
    add     r12, r12, #1

    b       render

@ ---- common: wait for start of frame, start timer, returns r4=IO base ----
sync_frame:
    mov     r4, #0x04000000
1:  ldrh    r1, [r4, #6]
    cmp     r1, #0
    bne     1b                    @ wait until VCOUNT==0
    mov     r6, #0x04000000
    orr     r6, r6, #0x100
    mov     r1, #0
    strh    r1, [r6, #2]
    strh    r1, [r6]
    mov     r1, #0x80
    strh    r1, [r6, #2]          @ timer0 running, prescaler 1
    bx      lr

stop_timer:
    mov     r1, #0
    strh    r1, [r6, #2]
    bx      lr

run_vblank:
    stmfd   sp!, {lr}
    mov     r4, #0x04000000
    mov     r1, #0
    mov     r3, #0x04000000
    orr     r3, r3, #0x200
    strh    r1, [r3, #8]          @ IME=0
    mov     r1, #0x03000000
    mov     r2, #0
    str     r2, [r1, #4]          @ irq count = 0
2:  ldrh    r2, [r4, #6]
    cmp     r2, #0
    beq     2b
    bl      sync_frame
    @ timer2: reload 0xFE00 (512 cycles), prescaler 1, irq enable
    mov     r7, #0x04000000
    orr     r7, r7, #0x108
    mov     r1, #0xFE00
    strh    r1, [r7]
    mov     r1, #0xC0
    strh    r1, [r7, #2]
    mov     r1, #0x20
    mov     r2, #0x04000000
    orr     r2, r2, #0x200
    strh    r1, [r2]              @ IE = timer2
    mov     r1, #1
    strh    r1, [r2, #8]          @ IME = 1
    mov     r1, #0x03000000
3:  ldr     r2, [r1, #4]
    cmp     r2, #0
    beq     3b
    ldr     r5, [r1]
    bl      stop_timer
    mov     r1, #0
    mov     r2, #0x04000000
    orr     r2, r2, #0x200
    strh    r1, [r2, #8]
    ldmfd   sp!, {pc}

run_hblank:
    stmfd   sp!, {lr}
    mov     r4, #0x04000000
    mov     r1, #0
    mov     r3, #0x04000000
    orr     r3, r3, #0x200
    strh    r1, [r3, #8]
    mov     r1, #0x03000000
    mov     r2, #0
    str     r2, [r1, #4]
2:  ldrh    r2, [r4, #6]
    cmp     r2, #0
    beq     2b
    bl      sync_frame
    mov     r1, #0x10
    strh    r1, [r4, #4]          @ hblank irq enable
    mov     r1, #2
    mov     r2, #0x04000000
    orr     r2, r2, #0x200
    strh    r1, [r2]
    mov     r1, #1
    strh    r1, [r2, #8]
    mov     r1, #0x03000000
3:  ldr     r2, [r1, #4]
    cmp     r2, #0
    beq     3b
    ldr     r5, [r1]
    bl      stop_timer
    mov     r1, #0
    mov     r2, #0x04000000
    orr     r2, r2, #0x200
    strh    r1, [r2, #8]
    ldmfd   sp!, {pc}

run_vcount:
    stmfd   sp!, {lr}
    mov     r4, #0x04000000
    mov     r1, #0
    mov     r3, #0x04000000
    orr     r3, r3, #0x200
    strh    r1, [r3, #8]
    mov     r1, #0x03000000
    mov     r2, #0
    str     r2, [r1, #4]
2:  ldrh    r2, [r4, #6]
    cmp     r2, #0
    beq     2b
    bl      sync_frame
    mov     r1, #0x64            @ LYC=100
    mov     r1, r1, lsl #8
    orr     r1, r1, #0x20        @ vcount irq enable
    strh    r1, [r4, #4]
    mov     r1, #4
    mov     r2, #0x04000000
    orr     r2, r2, #0x200
    strh    r1, [r2]
    mov     r1, #1
    strh    r1, [r2, #8]
    mov     r1, #0x03000000
3:  ldr     r2, [r1, #4]
    cmp     r2, #0
    beq     3b
    ldr     r5, [r1]
    bl      stop_timer
    mov     r1, #0
    mov     r2, #0x04000000
    orr     r2, r2, #0x200
    strh    r1, [r2, #8]
    ldmfd   sp!, {pc}

@ poll DISPSTAT until the vblank flag appears, report timer
run_flag_vb:
    stmfd   sp!, {lr}
    mov     r4, #0x04000000
2:  ldrh    r2, [r4, #6]
    cmp     r2, #0
    beq     2b
    bl      sync_frame
3:  ldrh    r2, [r4, #4]
    tst     r2, #1
    beq     3b
    ldrh    r5, [r6]
    bl      stop_timer
    ldmfd   sp!, {pc}

run_flag_hb:
    stmfd   sp!, {lr}
    mov     r4, #0x04000000
2:  ldrh    r2, [r4, #6]
    cmp     r2, #0
    beq     2b
    bl      sync_frame
3:  ldrh    r2, [r4, #4]
    tst     r2, #2
    beq     3b
    ldrh    r5, [r6]
    bl      stop_timer
    ldmfd   sp!, {pc}

@ time until VCOUNT becomes 1
run_vcount_inc:
    stmfd   sp!, {lr}
    mov     r4, #0x04000000
2:  ldrh    r2, [r4, #6]
    cmp     r2, #0
    beq     2b
    bl      sync_frame
3:  ldrh    r2, [r4, #6]
    cmp     r2, #1
    bne     3b
    ldrh    r5, [r6]
    bl      stop_timer
    ldmfd   sp!, {pc}

irq_handler:
    mov     r0, #0x04000000
    orr     r0, r0, #0x100
    ldrh    r1, [r0]              @ timer0 value
    mov     r2, #0x03000000
    str     r1, [r2]
    mov     r0, #0x04000000
    orr     r0, r0, #0x200
    ldrh    r3, [r0, #2]
    strh    r3, [r0, #2]          @ ack IF
    ldr     r1, [r2, #4]
    add     r1, r1, #1
    str     r1, [r2, #4]
    mov     r1, #0
    strh    r1, [r0]              @ IE = 0 to stop further irqs
    bx      lr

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
