@ Reads KEYINPUT at several points in the frame so we can see exactly when a
@ host-side set-keys becomes visible.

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

    mov     r10, #0                @ frame counter
    mov     r11, #0x03000000
    orr     r11, r11, #0x1000      @ sample buffer

loop:
    mov     r0, #0x04000000
    mov     r8, #0                 @ sample index
    @ sample at VCOUNT = 0, 40, 80, 120, 161, 200
    mov     r7, #0
1:  bl      wait_vc
    bl      sample
    mov     r7, #40
    bl      wait_vc
    bl      sample
    mov     r7, #80
    bl      wait_vc
    bl      sample
    mov     r7, #120
    bl      wait_vc
    bl      sample
    mov     r7, #161
    bl      wait_vc
    bl      sample
    mov     r7, #200
    bl      wait_vc
    bl      sample
    add     r10, r10, #1
    @ render the 6 samples plus the frame counter
    mov     r6, r10
    mov     r7, #0
    bl      draw_row
    mov     r9, #0
2:  mov     r3, r9, lsl #2
    ldr     r6, [r11, r3]
    add     r7, r9, #1
    bl      draw_row
    add     r9, r9, #1
    cmp     r9, #6
    blo     2b
    b       loop

wait_vc:
    mov     r0, #0x04000000
3:  ldrh    r1, [r0, #6]
    cmp     r1, r7
    bne     3b
    bx      lr

sample:
    mov     r0, #0x04000000
    orr     r0, r0, #0x130
    ldrh    r1, [r0]
    mov     r2, r8, lsl #2
    str     r1, [r11, r2]
    add     r8, r8, #1
    bx      lr

@ r6 = value, r7 = row
draw_row:
    stmfd   sp!, {r0-r5, r7, r8, r9, lr}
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
    ldmfd   sp!, {r0-r5, r7, r8, r9, lr}
    bx      lr
