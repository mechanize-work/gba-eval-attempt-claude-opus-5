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
    strh    r1, [r4, #0x24]       @ SOUNDCNT_X master on
    mov     r1, #2
    strh    r1, [r4, #0x22]       @ SOUNDCNT_H psg 100%
    mov     r1, #0x44
    mov     r1, r1, lsl #8
    orr     r1, r1, #0x77
    strh    r1, [r4, #0x20]       @ SOUNDCNT_L ch3 L+R, vol 7/7

    @ wave RAM (bank 1 accessible while bank 0 selected): ramp
    mov     r1, #0x40
    strh    r1, [r4, #0x10]       @ select bank 1 so writes land in bank 0
    mov     r2, #0x04000000
    orr     r2, r2, #0x90
    ldr     r3, =0x32107654
    str     r3, [r2]
    ldr     r3, =0xBA98FEDC
    str     r3, [r2, #4]
    ldr     r3, =0x32107654
    str     r3, [r2, #8]
    ldr     r3, =0xBA98FEDC
    str     r3, [r2, #12]
    b       cont
    .ltorg
cont:
    mov     r1, #0x80
    strh    r1, [r4, #0x10]       @ SOUND3CNT_L: dac on, bank 0, 1 bank
    mov     r1, #0x20
    mov     r1, r1, lsl #8
    strh    r1, [r4, #0x12]       @ SOUND3CNT_H: volume 100%
    mov     r1, #0x80
    mov     r1, r1, lsl #8
    orr     r1, r1, #0x400
    strh    r1, [r4, #0x14]       @ SOUND3CNT_X: freq 0x400, trigger
1:  b       1b
