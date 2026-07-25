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


    @ second buffer at 0x02002000: alternating 4 bytes +64 / 4 bytes -64
    mov     r1, #0x02000000
    orr     r1, r1, #0x2000
    mov     r3, #0
2:  str     r4, [r1], #4
    str     r5, [r1], #4
    add     r3, r3, #8
    cmp     r3, #0x1000
    blo     2b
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
    mov     r1, #0x03
    mov     r1, r1, lsl #8
    orr     r1, r1, #0x04
    strh    r1, [r4, #0x22]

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

    @ timer0: reload = 0x10000-512 = 0xFE00, enable
    mov     r0, #0x04000000
    orr     r0, r0, #0x100
    mov     r1, #124
    orr     r1, r1, #64512
    strh    r1, [r0]
    mov     r1, #0x80
    strh    r1, [r0, #2]


    @ wait 8 frames, then restart DMA1 from the second buffer
    mov     r5, #8
    mov     r6, #0x04000000
7:  ldrh    r1, [r6, #6]
    cmp     r1, #100
    bne     7b
6:  ldrh    r1, [r6, #6]
    cmp     r1, #100
    beq     6b
    subs    r5, r5, #1
    bne     7b
    mov     r0, #0x04000000
    orr     r0, r0, #0xBC
    mov     r1, #0
    strh    r1, [r0, #10]          @ DMA1CNT_H = 0 (disable)
    mov     r1, #0x02000000
    orr     r1, r1, #0x2000
    str     r1, [r0]               @ new source
    mov     r1, #0xB600
    strh    r1, [r0, #10]          @ re-enable
1:  b       1b
