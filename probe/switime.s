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
    mov     r4, #0x04000000
    orr     r4, r4, #0x100
.macro REC reg
    str     \reg, [r11], #4
    add     r12, r12, #1
.endm
.macro TSTART
    mov     r1, #0
    strh    r1, [r4, #2]
    strh    r1, [r4]
    mov     r1, #0x80
    strh    r1, [r4, #2]
.endm
.macro TEND
    ldrh    r5, [r4]
    mov     r1, #0
    strh    r1, [r4, #2]
    REC     r5
.endm
    @ GetBiosChecksum: value and cycles
    TSTART
    swi     #0xD0000
    TEND
    REC     r0
    @ Div
    TSTART
    mov     r0, #1000
    mov     r1, #7
    swi     #0x60000
    TEND
    REC     r0
    @ Sqrt
    TSTART
    mov     r0, #0x10000
    swi     #0x80000
    TEND
    REC     r0
    @ ArcTan2
    TSTART
    mov     r0, #100
    mov     r1, #200
    swi     #0xA0000
    TEND
    REC     r0
    @ CpuSet 64 words fill
    mov     r0, #0x03000000
    orr     r0, r0, #0x400
    mov     r1, #0x03000000
    orr     r1, r1, #0x800
    mov     r2, #64
    orr     r2, r2, #0x01000000
    TSTART
    swi     #0xB0000
    TEND
    @ CpuFastSet 64 words fill
    mov     r0, #0x03000000
    orr     r0, r0, #0x400
    mov     r1, #0x03000000
    orr     r1, r1, #0x800
    mov     r2, #64
    orr     r2, r2, #0x01000000
    TSTART
    swi     #0xC0000
    TEND
    @ BgAffineSet 1
    mov     r0, #0x03000000
    orr     r0, r0, #0x400
    mov     r1, #0x03000000
    orr     r1, r1, #0x800
    mov     r2, #1
    TSTART
    swi     #0xE0000
    TEND
    @ ObjAffineSet 1
    mov     r0, #0x03000000
    orr     r0, r0, #0x400
    mov     r1, #0x03000000
    orr     r1, r1, #0x800
    mov     r2, #1
    mov     r3, #2
    TSTART
    swi     #0xF0000
    TEND
    @ Halt-free: RegisterRamReset(0) timing
    mov     r0, #0
    TSTART
    swi     #0x10000
    TEND
    b       render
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
