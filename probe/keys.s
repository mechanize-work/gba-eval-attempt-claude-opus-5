@ Frame alignment probe: each vblank, increment a counter and render
@ row0 = vblank counter, row1 = 32-bit cycle counter (timer0 presc1024 + timer1 cascade)
@ row2 = current VCOUNT at the moment of rendering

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
    strh    r1, [r0]              @ DISPCNT = mode3 + BG2

    @ start cascaded timers 0/1 : timer0 prescaler 1024, timer1 cascade
    mov     r4, #0x04000000
    orr     r4, r4, #0x100
    mov     r1, #0
    strh    r1, [r4]              @ TM0 reload 0
    strh    r1, [r4, #4]          @ TM1 reload 0
    mov     r1, #0x84             @ enable, prescaler 1024
    strh    r1, [r4, #2]
    mov     r1, #0x84             @ enable + cascade
    strh    r1, [r4, #6]

    mov     r10, #0               @ vblank counter

loop:
    @ wait for VCOUNT == 160
    mov     r0, #0x04000000
1:  ldrh    r1, [r0, #6]
    cmp     r1, #160
    bne     1b
    add     r10, r10, #1

    @ read timers
    ldrh    r2, [r4]
    ldrh    r3, [r4, #4]
    orr     r2, r2, r3, lsl #16

    mov     r5, #0x04000000
    orr     r5, r5, #0x130
    ldrh    r5, [r5]              @ KEYINPUT

    mov     r6, r10
    mov     r7, #0
    bl      draw_row
    mov     r6, r2
    mov     r7, #1
    bl      draw_row
    mov     r6, r5
    mov     r7, #2
    bl      draw_row

    @ wait for VCOUNT != 160
    mov     r0, #0x04000000
2:  ldrh    r1, [r0, #6]
    cmp     r1, #160
    beq     2b
    b       loop

@ r6 = value, r7 = row
draw_row:
    mov     r9, #0x06000000
    mov     r2, #240
    mul     r3, r2, r7
    add     r3, r9, r3, lsl #1
    mov     r8, #0
d1: mov     r0, r6, lsr r8
    tst     r0, #1
    mov     r1, #0
    movne   r1, #0x7F00
    orrne   r1, r1, #0xFF
    strh    r1, [r3], #2
    add     r8, r8, #1
    cmp     r8, #32
    blt     d1
    bx      lr
