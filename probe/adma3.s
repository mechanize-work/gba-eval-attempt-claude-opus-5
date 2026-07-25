@ DirectSound probe: known sample pattern pushed to FIFO A by DMA at 32768 Hz.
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

    @ fill 0x02000000 with a pattern: 16 bytes of +64, 16 bytes of -64
    mov     r1, #0x02000000
    mov     r3, #0
    mov     r4, #0x40
    orr     r4, r4, #0x4000
    orr     r4, r4, #0x400000
    orr     r4, r4, #0x40000000    @ 0x40404040
    mov     r5, #0xC0
    orr     r5, r5, #0xC000
    orr     r5, r5, #0xC00000
    orr     r5, r5, #0xC0000000    @ 0xC0C0C0C0
1:  str     r4, [r1], #4
    str     r4, [r1], #4
    str     r4, [r1], #4
    str     r4, [r1], #4
    str     r5, [r1], #4
    str     r5, [r1], #4
    str     r5, [r1], #4
    str     r5, [r1], #4
    add     r3, r3, #32
    cmp     r3, #0x1000
    blo     1b

    @ wait 40 frames
    mov     r5, #40
    mov     r6, #0x04000000
9:  ldrh    r1, [r6, #6]
    cmp     r1, #100
    bne     9b
8:  ldrh    r1, [r6, #6]
    cmp     r1, #100
    beq     8b
    subs    r5, r5, #1
    bne     9b

    mov     r4, #0x04000000
    orr     r4, r4, #0x60
    mov     r1, #0x80
    strh    r1, [r4, #0x24]        @ SOUNDCNT_X = master on

    @ SOUNDCNT_H = DMA A 100% (bit2), A right(bit8)+left(bit9), timer0(bit10=0)
    mov     r1, #0x12
    mov     r1, r1, lsl #8
    orr     r1, r1, #0x0C
    strh    r1, [r4, #0x22]      @ A left, B right, both 100%, timer0

    @ DMA1: src=0x02000000 dst=0x040000A0
    mov     r0, #0x04000000
    orr     r0, r0, #0xBC          @ DMA1SAD
    mov     r1, #0x02000000
    str     r1, [r0]
    mov     r1, #0x04000000
    orr     r1, r1, #0xA0
    str     r1, [r0, #4]
    mov     r1, #0
    strh    r1, [r0, #8]
    mov     r1, #0xB600
    strh    r1, [r0, #10]          @ enable|repeat|32bit|dst fixed|timing3

    @ DMA2: src=0x02001000 dst=0x040000A4
    mov     r0, #0x04000000
    orr     r0, r0, #0xC8          @ DMA2SAD
    mov     r1, #0x02000000
    orr     r1, r1, #0x1000
    str     r1, [r0]
    mov     r1, #0x04000000
    orr     r1, r1, #0xA4
    str     r1, [r0, #4]
    mov     r1, #0
    strh    r1, [r0, #8]
    mov     r1, #0xB600
    strh    r1, [r0, #10]

    @ timer0: reload = 0x10000-512 = 0xFE00, enable
    mov     r0, #0x04000000
    orr     r0, r0, #0x100
    mov     r1, #0xFB00
    orr     r1, r1, #0xD8
    strh    r1, [r0]
    mov     r1, #0x80
    strh    r1, [r0, #2]

1:  b       1b
