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
    mov     r11, #0x02000000
    orr     r11, r11, #0x8000
    mov     r12, #0
.macro REC reg
    str     \reg, [r11], #4
    add     r12, r12, #1
.endm
    mov     r0, #0
    ldr     r2, [r0]
    REC     r2
    @ install irq handler
    ldr     r0, =handler
    mov     r1, #0x03000000
    orr     r1, r1, #0x7F00
    orr     r1, r1, #0xFC
    str     r0, [r1]
    mov     r0, #0x04000000
    mov     r1, #8                  @ vblank irq enable in DISPSTAT
    strh    r1, [r0, #4]
    add     r3, r0, #0x200
    mov     r1, #1
    strh    r1, [r3]                @ IE = vblank
    strh    r1, [r3, #8]            @ IME = 1
    @ enable irqs in cpsr
    mrs     r0, cpsr
    bic     r0, r0, #0x80
    msr     cpsr_c, r0
    mov     r10, #0
1:  cmp     r10, #0
    beq     1b
    @ irq happened: r10 holds the value read inside the handler
    REC     r10
    mov     r0, #0
    ldr     r2, [r0]
    REC     r2
    @ vblankintrwait swi
    mov     r0, #1
    mov     r1, #1
    swi     #0x40000
    mov     r0, #0
    ldr     r2, [r0]
    REC     r2
    b       render
    .ltorg
handler:
    mov     r0, #0
    ldr     r10, [r0]
    mov     r0, #0x04000000
    add     r3, r0, #0x200
    mov     r1, #1
    strh    r1, [r3, #2]
    mov     r1, #0x03000000
    orr     r1, r1, #0x7F00
    orr     r1, r1, #0xF8
    ldrh    r2, [r1]
    orr     r2, r2, #1
    strh    r2, [r1]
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
