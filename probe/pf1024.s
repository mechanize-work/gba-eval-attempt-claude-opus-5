@ PSG audio probe: channel 1 square wave, max volume, 50% duty.
@ Lets us measure the reference's PSG -> output scaling exactly.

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
    strh    r1, [r0]              @ DISPCNT mode3

    @ wait 40 frames so the trigger time is well past boot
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

    @ sound master enable: SOUNDCNT_X (0x4000084) = 0x80
    mov     r4, #0x04000000
    orr     r4, r4, #0x60         @ r4 = 0x4000060 (sound regs base)
    mov     r1, #0x80
    strh    r1, [r4, #0x24]       @ 0x84 SOUNDCNT_X

    @ SOUNDCNT_H (0x82) = PSG at 100% (bits0-1 = 2)
    mov     r1, #2
    strh    r1, [r4, #0x22]

    @ SOUNDCNT_L (0x80): master vol L=7 R=7, enable ch1 L+R
    mov     r1, #0x11             @ ch1 right(bit8)/left(bit12) -> 0x1100
    mov     r1, r1, lsl #8
    orr     r1, r1, #0x77         @ volumes
    strh    r1, [r4, #0x20]

    @ channel 1: no sweep
    mov     r1, #0
    strh    r1, [r4, #0x00]       @ SOUND1CNT_L sweep off
    @ SOUND1CNT_H: duty 50% (2<<6), envelope initial 15, no envelope step
    mov     r1, #0xF0
    mov     r1, r1, lsl #8        @ initial volume 15 -> bits 12-15
    orr     r1, r1, #0x80         @ duty = 2 (50%)
    strh    r1, [r4, #0x02]
    @ SOUND1CNT_X: freq = 1024 -> 131072/(2048-1024) = 128 Hz, trigger
    mov     r1, #0x80
    mov     r1, r1, lsl #8        @ 0x8000 restart
    orr     r1, r1, #0x400        @ freq bits 0-10 = 0x400
    strh    r1, [r4, #0x04]

1:  b       1b
