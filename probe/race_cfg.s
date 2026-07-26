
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
    orr     r1, r1, #3
    strh    r1, [r12]              @ mode 3, so the frame is a flat colour
    @ buffer = 0,1,2,... over 1K, written before the sound is set up
    mov     r1, #0x03000000
    orr     r1, r1, #0x100
    mov     r2, #0
2:  strb    r2, [r1, r2]
    add     r2, r2, #1
    mov     r3, #0x400
    cmp     r2, r3
    blo     2b
    @ sound on, DirectSound A both sides off timer 0, FIFO A reset
    mov     r0, #0x04000000
    orr     r0, r0, #0x80
    mov     r1, #0x80
    strh    r1, [r0, #4]           @ SOUNDCNT_X
    mov     r1, #0x0B
    mov     r1, r1, lsl #8
    orr     r1, r1, #4
    strh    r1, [r0, #2]           @ SOUNDCNT_H
    @ DMA1: buffer -> FIFO A, repeat, 32-bit, special
    mov     r1, #0x03000000        @ buffer in IWRAM
    orr     r1, r1, #0x100
    mov     r0, #0x04000000
    orr     r0, r0, #0xBC
    str     r1, [r0]
    mov     r2, #0x04000000
    orr     r2, r2, #0xA0
    str     r2, [r0, #4]
    mov     r2, #4
    strh    r2, [r0, #8]
    mov     r2, #182
    mov     r2, r2, lsl #8         @ enable, repeat, 32-bit, special
    strh    r2, [r0, #10]
    @ timer 0 drives the FIFO
    mov     r0, #0x04000000
    orr     r0, r0, #0x100
    mov     r2, #0
    orr     r2, r2, #64512
    strh    r2, [r0]
    mov     r2, #0x80
    strh    r2, [r0, #2]
    mov     r5, #0x04000000
    orr     r5, r5, #6
3:  ldrh    r0, [r5]
    cmp     r0, #100
    bne     3b
4:  ldrh    r0, [r5]
    cmp     r0, #100
    beq     4b
5:  ldrh    r0, [r5]
    cmp     r0, #100
    bne     5b
    mov     r0, #0x04000000
    orr     r0, r0, #0xBC
    mov     r2, #0
    strh    r2, [r0, #10]          @ DMA1 off
    mov     r3, #0x04000000
    orr     r3, r3, #0x80
    mov     r2, #0x0B
    mov     r2, r2, lsl #8
    orr     r2, r2, #4
    strh    r2, [r3, #2]           @ SOUNDCNT_H again, FIFO A reset
    str     r1, [r0]               @ source back to the top of the buffer
    mov     r2, #0x04000000
    orr     r2, r2, #0xA0
    str     r2, [r0, #4]
    mov     r2, #4
    strh    r2, [r0, #8]
    mov     r2, #0xB6
    mov     r2, r2, lsl #8
    strh    r2, [r0, #10]
9:  b       9b
