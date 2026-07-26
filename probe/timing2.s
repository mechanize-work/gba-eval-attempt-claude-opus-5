
.arm
.section .text
.global _start
_start:
    b       main
    .space  0xBC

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
    str     r5, [r11], #4
    add     r12, r12, #1
.endm

@ wait until VCOUNT == \v so every block starts at the same beam position
.macro SYNC v
    mov     r5, #0x04000000
    orr     r5, r5, #6
9998:
    ldrh    r1, [r5]
    cmp     r1, #\v
    bne     9998b
.endm

.macro WAIT val
    mov     r0, #0x04000000
    orr     r0, r0, #0x200
    orr     r0, r0, #4
    mov     r1, #(\val & 0xFF00)
    orr     r1, r1, #(\val & 0xFF)
    strh    r1, [r0]
.endm

main:
    mov     sp, #0x03000000
    orr     sp, sp, #0x7F00
    mov     r0, #0x04000000
    mov     r1, #0x400
    orr     r1, r1, #3
    strh    r1, [r0]
    mov     r1, #0x06000000
    mov     r2, #0
    mov     r3, #0x4B00
1:  str     r2, [r1], #4
    subs    r3, r3, #1
    bne     1b
    mov     r11, #0x02000000
    orr     r11, r11, #0x8000
    mov     r12, #0
    mov     r4, #0x04000000
    orr     r4, r4, #0x100
    WAIT    0

    @ ---- a_nop.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    TEND
    @ ---- a_nop.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    TEND
    @ ---- a_ldr_iw.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    TEND
    @ ---- a_ldr_iw.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    TEND
    @ ---- a_ldrh_iw.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    ldrh    r0, [r7]
    ldrh    r0, [r7]
    ldrh    r0, [r7]
    ldrh    r0, [r7]
    ldrh    r0, [r7]
    ldrh    r0, [r7]
    ldrh    r0, [r7]
    ldrh    r0, [r7]
    TEND
    @ ---- a_ldrh_iw.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    ldrh    r0, [r7]
    ldrh    r0, [r7]
    ldrh    r0, [r7]
    ldrh    r0, [r7]
    ldrh    r0, [r7]
    ldrh    r0, [r7]
    ldrh    r0, [r7]
    ldrh    r0, [r7]
    ldrh    r0, [r7]
    ldrh    r0, [r7]
    ldrh    r0, [r7]
    ldrh    r0, [r7]
    ldrh    r0, [r7]
    ldrh    r0, [r7]
    ldrh    r0, [r7]
    ldrh    r0, [r7]
    ldrh    r0, [r7]
    ldrh    r0, [r7]
    ldrh    r0, [r7]
    ldrh    r0, [r7]
    ldrh    r0, [r7]
    ldrh    r0, [r7]
    ldrh    r0, [r7]
    ldrh    r0, [r7]
    ldrh    r0, [r7]
    ldrh    r0, [r7]
    ldrh    r0, [r7]
    ldrh    r0, [r7]
    ldrh    r0, [r7]
    ldrh    r0, [r7]
    ldrh    r0, [r7]
    ldrh    r0, [r7]
    ldrh    r0, [r7]
    ldrh    r0, [r7]
    ldrh    r0, [r7]
    ldrh    r0, [r7]
    ldrh    r0, [r7]
    ldrh    r0, [r7]
    ldrh    r0, [r7]
    ldrh    r0, [r7]
    TEND
    @ ---- a_ldrb_iw.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    ldrb    r0, [r7]
    ldrb    r0, [r7]
    ldrb    r0, [r7]
    ldrb    r0, [r7]
    ldrb    r0, [r7]
    ldrb    r0, [r7]
    ldrb    r0, [r7]
    ldrb    r0, [r7]
    TEND
    @ ---- a_ldrb_iw.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    ldrb    r0, [r7]
    ldrb    r0, [r7]
    ldrb    r0, [r7]
    ldrb    r0, [r7]
    ldrb    r0, [r7]
    ldrb    r0, [r7]
    ldrb    r0, [r7]
    ldrb    r0, [r7]
    ldrb    r0, [r7]
    ldrb    r0, [r7]
    ldrb    r0, [r7]
    ldrb    r0, [r7]
    ldrb    r0, [r7]
    ldrb    r0, [r7]
    ldrb    r0, [r7]
    ldrb    r0, [r7]
    ldrb    r0, [r7]
    ldrb    r0, [r7]
    ldrb    r0, [r7]
    ldrb    r0, [r7]
    ldrb    r0, [r7]
    ldrb    r0, [r7]
    ldrb    r0, [r7]
    ldrb    r0, [r7]
    ldrb    r0, [r7]
    ldrb    r0, [r7]
    ldrb    r0, [r7]
    ldrb    r0, [r7]
    ldrb    r0, [r7]
    ldrb    r0, [r7]
    ldrb    r0, [r7]
    ldrb    r0, [r7]
    ldrb    r0, [r7]
    ldrb    r0, [r7]
    ldrb    r0, [r7]
    ldrb    r0, [r7]
    ldrb    r0, [r7]
    ldrb    r0, [r7]
    ldrb    r0, [r7]
    ldrb    r0, [r7]
    TEND
    @ ---- a_str_iw.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    str     r0, [r7]
    str     r0, [r7]
    str     r0, [r7]
    str     r0, [r7]
    str     r0, [r7]
    str     r0, [r7]
    str     r0, [r7]
    str     r0, [r7]
    TEND
    @ ---- a_str_iw.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    str     r0, [r7]
    str     r0, [r7]
    str     r0, [r7]
    str     r0, [r7]
    str     r0, [r7]
    str     r0, [r7]
    str     r0, [r7]
    str     r0, [r7]
    str     r0, [r7]
    str     r0, [r7]
    str     r0, [r7]
    str     r0, [r7]
    str     r0, [r7]
    str     r0, [r7]
    str     r0, [r7]
    str     r0, [r7]
    str     r0, [r7]
    str     r0, [r7]
    str     r0, [r7]
    str     r0, [r7]
    str     r0, [r7]
    str     r0, [r7]
    str     r0, [r7]
    str     r0, [r7]
    str     r0, [r7]
    str     r0, [r7]
    str     r0, [r7]
    str     r0, [r7]
    str     r0, [r7]
    str     r0, [r7]
    str     r0, [r7]
    str     r0, [r7]
    str     r0, [r7]
    str     r0, [r7]
    str     r0, [r7]
    str     r0, [r7]
    str     r0, [r7]
    str     r0, [r7]
    str     r0, [r7]
    str     r0, [r7]
    TEND
    @ ---- a_strh_iw.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    strh    r0, [r7]
    strh    r0, [r7]
    strh    r0, [r7]
    strh    r0, [r7]
    strh    r0, [r7]
    strh    r0, [r7]
    strh    r0, [r7]
    strh    r0, [r7]
    TEND
    @ ---- a_strh_iw.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    strh    r0, [r7]
    strh    r0, [r7]
    strh    r0, [r7]
    strh    r0, [r7]
    strh    r0, [r7]
    strh    r0, [r7]
    strh    r0, [r7]
    strh    r0, [r7]
    strh    r0, [r7]
    strh    r0, [r7]
    strh    r0, [r7]
    strh    r0, [r7]
    strh    r0, [r7]
    strh    r0, [r7]
    strh    r0, [r7]
    strh    r0, [r7]
    strh    r0, [r7]
    strh    r0, [r7]
    strh    r0, [r7]
    strh    r0, [r7]
    strh    r0, [r7]
    strh    r0, [r7]
    strh    r0, [r7]
    strh    r0, [r7]
    strh    r0, [r7]
    strh    r0, [r7]
    strh    r0, [r7]
    strh    r0, [r7]
    strh    r0, [r7]
    strh    r0, [r7]
    strh    r0, [r7]
    strh    r0, [r7]
    strh    r0, [r7]
    strh    r0, [r7]
    strh    r0, [r7]
    strh    r0, [r7]
    strh    r0, [r7]
    strh    r0, [r7]
    strh    r0, [r7]
    strh    r0, [r7]
    TEND
    @ ---- a_ldr_ew.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    ldr     r0, [r6]
    ldr     r0, [r6]
    ldr     r0, [r6]
    ldr     r0, [r6]
    ldr     r0, [r6]
    ldr     r0, [r6]
    ldr     r0, [r6]
    ldr     r0, [r6]
    TEND
    @ ---- a_ldr_ew.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    ldr     r0, [r6]
    ldr     r0, [r6]
    ldr     r0, [r6]
    ldr     r0, [r6]
    ldr     r0, [r6]
    ldr     r0, [r6]
    ldr     r0, [r6]
    ldr     r0, [r6]
    ldr     r0, [r6]
    ldr     r0, [r6]
    ldr     r0, [r6]
    ldr     r0, [r6]
    ldr     r0, [r6]
    ldr     r0, [r6]
    ldr     r0, [r6]
    ldr     r0, [r6]
    ldr     r0, [r6]
    ldr     r0, [r6]
    ldr     r0, [r6]
    ldr     r0, [r6]
    ldr     r0, [r6]
    ldr     r0, [r6]
    ldr     r0, [r6]
    ldr     r0, [r6]
    ldr     r0, [r6]
    ldr     r0, [r6]
    ldr     r0, [r6]
    ldr     r0, [r6]
    ldr     r0, [r6]
    ldr     r0, [r6]
    ldr     r0, [r6]
    ldr     r0, [r6]
    ldr     r0, [r6]
    ldr     r0, [r6]
    ldr     r0, [r6]
    ldr     r0, [r6]
    ldr     r0, [r6]
    ldr     r0, [r6]
    ldr     r0, [r6]
    ldr     r0, [r6]
    TEND
    @ ---- a_ldrh_ew.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    ldrh    r0, [r6]
    ldrh    r0, [r6]
    ldrh    r0, [r6]
    ldrh    r0, [r6]
    ldrh    r0, [r6]
    ldrh    r0, [r6]
    ldrh    r0, [r6]
    ldrh    r0, [r6]
    TEND
    @ ---- a_ldrh_ew.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    ldrh    r0, [r6]
    ldrh    r0, [r6]
    ldrh    r0, [r6]
    ldrh    r0, [r6]
    ldrh    r0, [r6]
    ldrh    r0, [r6]
    ldrh    r0, [r6]
    ldrh    r0, [r6]
    ldrh    r0, [r6]
    ldrh    r0, [r6]
    ldrh    r0, [r6]
    ldrh    r0, [r6]
    ldrh    r0, [r6]
    ldrh    r0, [r6]
    ldrh    r0, [r6]
    ldrh    r0, [r6]
    ldrh    r0, [r6]
    ldrh    r0, [r6]
    ldrh    r0, [r6]
    ldrh    r0, [r6]
    ldrh    r0, [r6]
    ldrh    r0, [r6]
    ldrh    r0, [r6]
    ldrh    r0, [r6]
    ldrh    r0, [r6]
    ldrh    r0, [r6]
    ldrh    r0, [r6]
    ldrh    r0, [r6]
    ldrh    r0, [r6]
    ldrh    r0, [r6]
    ldrh    r0, [r6]
    ldrh    r0, [r6]
    ldrh    r0, [r6]
    ldrh    r0, [r6]
    ldrh    r0, [r6]
    ldrh    r0, [r6]
    ldrh    r0, [r6]
    ldrh    r0, [r6]
    ldrh    r0, [r6]
    ldrh    r0, [r6]
    TEND
    @ ---- a_str_ew.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    str     r0, [r6]
    str     r0, [r6]
    str     r0, [r6]
    str     r0, [r6]
    str     r0, [r6]
    str     r0, [r6]
    str     r0, [r6]
    str     r0, [r6]
    TEND
    @ ---- a_str_ew.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    str     r0, [r6]
    str     r0, [r6]
    str     r0, [r6]
    str     r0, [r6]
    str     r0, [r6]
    str     r0, [r6]
    str     r0, [r6]
    str     r0, [r6]
    str     r0, [r6]
    str     r0, [r6]
    str     r0, [r6]
    str     r0, [r6]
    str     r0, [r6]
    str     r0, [r6]
    str     r0, [r6]
    str     r0, [r6]
    str     r0, [r6]
    str     r0, [r6]
    str     r0, [r6]
    str     r0, [r6]
    str     r0, [r6]
    str     r0, [r6]
    str     r0, [r6]
    str     r0, [r6]
    str     r0, [r6]
    str     r0, [r6]
    str     r0, [r6]
    str     r0, [r6]
    str     r0, [r6]
    str     r0, [r6]
    str     r0, [r6]
    str     r0, [r6]
    str     r0, [r6]
    str     r0, [r6]
    str     r0, [r6]
    str     r0, [r6]
    str     r0, [r6]
    str     r0, [r6]
    str     r0, [r6]
    str     r0, [r6]
    TEND
    @ ---- a_strh_ew.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    strh    r0, [r6]
    strh    r0, [r6]
    strh    r0, [r6]
    strh    r0, [r6]
    strh    r0, [r6]
    strh    r0, [r6]
    strh    r0, [r6]
    strh    r0, [r6]
    TEND
    @ ---- a_strh_ew.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    strh    r0, [r6]
    strh    r0, [r6]
    strh    r0, [r6]
    strh    r0, [r6]
    strh    r0, [r6]
    strh    r0, [r6]
    strh    r0, [r6]
    strh    r0, [r6]
    strh    r0, [r6]
    strh    r0, [r6]
    strh    r0, [r6]
    strh    r0, [r6]
    strh    r0, [r6]
    strh    r0, [r6]
    strh    r0, [r6]
    strh    r0, [r6]
    strh    r0, [r6]
    strh    r0, [r6]
    strh    r0, [r6]
    strh    r0, [r6]
    strh    r0, [r6]
    strh    r0, [r6]
    strh    r0, [r6]
    strh    r0, [r6]
    strh    r0, [r6]
    strh    r0, [r6]
    strh    r0, [r6]
    strh    r0, [r6]
    strh    r0, [r6]
    strh    r0, [r6]
    strh    r0, [r6]
    strh    r0, [r6]
    strh    r0, [r6]
    strh    r0, [r6]
    strh    r0, [r6]
    strh    r0, [r6]
    strh    r0, [r6]
    strh    r0, [r6]
    strh    r0, [r6]
    strh    r0, [r6]
    TEND
    @ ---- a_ldr_rom.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    ldr     r0, [r9]
    ldr     r0, [r9]
    ldr     r0, [r9]
    ldr     r0, [r9]
    ldr     r0, [r9]
    ldr     r0, [r9]
    ldr     r0, [r9]
    ldr     r0, [r9]
    TEND
    @ ---- a_ldr_rom.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    ldr     r0, [r9]
    ldr     r0, [r9]
    ldr     r0, [r9]
    ldr     r0, [r9]
    ldr     r0, [r9]
    ldr     r0, [r9]
    ldr     r0, [r9]
    ldr     r0, [r9]
    ldr     r0, [r9]
    ldr     r0, [r9]
    ldr     r0, [r9]
    ldr     r0, [r9]
    ldr     r0, [r9]
    ldr     r0, [r9]
    ldr     r0, [r9]
    ldr     r0, [r9]
    ldr     r0, [r9]
    ldr     r0, [r9]
    ldr     r0, [r9]
    ldr     r0, [r9]
    ldr     r0, [r9]
    ldr     r0, [r9]
    ldr     r0, [r9]
    ldr     r0, [r9]
    ldr     r0, [r9]
    ldr     r0, [r9]
    ldr     r0, [r9]
    ldr     r0, [r9]
    ldr     r0, [r9]
    ldr     r0, [r9]
    ldr     r0, [r9]
    ldr     r0, [r9]
    ldr     r0, [r9]
    ldr     r0, [r9]
    ldr     r0, [r9]
    ldr     r0, [r9]
    ldr     r0, [r9]
    ldr     r0, [r9]
    ldr     r0, [r9]
    ldr     r0, [r9]
    TEND
    @ ---- a_ldrh_rom.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    ldrh    r0, [r9]
    ldrh    r0, [r9]
    ldrh    r0, [r9]
    ldrh    r0, [r9]
    ldrh    r0, [r9]
    ldrh    r0, [r9]
    ldrh    r0, [r9]
    ldrh    r0, [r9]
    TEND
    @ ---- a_ldrh_rom.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    ldrh    r0, [r9]
    ldrh    r0, [r9]
    ldrh    r0, [r9]
    ldrh    r0, [r9]
    ldrh    r0, [r9]
    ldrh    r0, [r9]
    ldrh    r0, [r9]
    ldrh    r0, [r9]
    ldrh    r0, [r9]
    ldrh    r0, [r9]
    ldrh    r0, [r9]
    ldrh    r0, [r9]
    ldrh    r0, [r9]
    ldrh    r0, [r9]
    ldrh    r0, [r9]
    ldrh    r0, [r9]
    ldrh    r0, [r9]
    ldrh    r0, [r9]
    ldrh    r0, [r9]
    ldrh    r0, [r9]
    ldrh    r0, [r9]
    ldrh    r0, [r9]
    ldrh    r0, [r9]
    ldrh    r0, [r9]
    ldrh    r0, [r9]
    ldrh    r0, [r9]
    ldrh    r0, [r9]
    ldrh    r0, [r9]
    ldrh    r0, [r9]
    ldrh    r0, [r9]
    ldrh    r0, [r9]
    ldrh    r0, [r9]
    ldrh    r0, [r9]
    ldrh    r0, [r9]
    ldrh    r0, [r9]
    ldrh    r0, [r9]
    ldrh    r0, [r9]
    ldrh    r0, [r9]
    ldrh    r0, [r9]
    ldrh    r0, [r9]
    TEND
    @ ---- a_ldr_vr.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    TEND
    @ ---- a_ldr_vr.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    TEND
    @ ---- a_ldrh_vr.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    TEND
    @ ---- a_ldrh_vr.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    TEND
    @ ---- a_str_vr.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    TEND
    @ ---- a_str_vr.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    TEND
    @ ---- a_strh_vr.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    TEND
    @ ---- a_strh_vr.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    TEND
    @ ---- a_mul.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    mov     r3, #0xFF
    mov     r0, #3
    SYNC    162
    TSTART
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    TEND
    @ ---- a_mul.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    mov     r3, #0xFF
    mov     r0, #3
    SYNC    162
    TSTART
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    TEND
    @ ---- a_mul4.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    mvn     r3, #0
    mov     r0, #3
    SYNC    162
    TSTART
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    TEND
    @ ---- a_mul4.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    mvn     r3, #0
    mov     r0, #3
    SYNC    162
    TSTART
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    mul     r2, r0, r3
    TEND
    @ ---- a_b.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    TEND
    @ ---- a_b.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    TEND
    @ ---- a_ldm4_iw.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    ldmia   r7, {r0-r3}
    ldmia   r7, {r0-r3}
    ldmia   r7, {r0-r3}
    ldmia   r7, {r0-r3}
    ldmia   r7, {r0-r3}
    ldmia   r7, {r0-r3}
    ldmia   r7, {r0-r3}
    ldmia   r7, {r0-r3}
    TEND
    @ ---- a_ldm4_iw.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    ldmia   r7, {r0-r3}
    ldmia   r7, {r0-r3}
    ldmia   r7, {r0-r3}
    ldmia   r7, {r0-r3}
    ldmia   r7, {r0-r3}
    ldmia   r7, {r0-r3}
    ldmia   r7, {r0-r3}
    ldmia   r7, {r0-r3}
    ldmia   r7, {r0-r3}
    ldmia   r7, {r0-r3}
    ldmia   r7, {r0-r3}
    ldmia   r7, {r0-r3}
    ldmia   r7, {r0-r3}
    ldmia   r7, {r0-r3}
    ldmia   r7, {r0-r3}
    ldmia   r7, {r0-r3}
    ldmia   r7, {r0-r3}
    ldmia   r7, {r0-r3}
    ldmia   r7, {r0-r3}
    ldmia   r7, {r0-r3}
    ldmia   r7, {r0-r3}
    ldmia   r7, {r0-r3}
    ldmia   r7, {r0-r3}
    ldmia   r7, {r0-r3}
    ldmia   r7, {r0-r3}
    ldmia   r7, {r0-r3}
    ldmia   r7, {r0-r3}
    ldmia   r7, {r0-r3}
    ldmia   r7, {r0-r3}
    ldmia   r7, {r0-r3}
    ldmia   r7, {r0-r3}
    ldmia   r7, {r0-r3}
    ldmia   r7, {r0-r3}
    ldmia   r7, {r0-r3}
    ldmia   r7, {r0-r3}
    ldmia   r7, {r0-r3}
    ldmia   r7, {r0-r3}
    ldmia   r7, {r0-r3}
    ldmia   r7, {r0-r3}
    ldmia   r7, {r0-r3}
    TEND
    @ ---- a_stm4_iw.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    stmia   r7, {r0-r3}
    stmia   r7, {r0-r3}
    stmia   r7, {r0-r3}
    stmia   r7, {r0-r3}
    stmia   r7, {r0-r3}
    stmia   r7, {r0-r3}
    stmia   r7, {r0-r3}
    stmia   r7, {r0-r3}
    TEND
    @ ---- a_stm4_iw.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    stmia   r7, {r0-r3}
    stmia   r7, {r0-r3}
    stmia   r7, {r0-r3}
    stmia   r7, {r0-r3}
    stmia   r7, {r0-r3}
    stmia   r7, {r0-r3}
    stmia   r7, {r0-r3}
    stmia   r7, {r0-r3}
    stmia   r7, {r0-r3}
    stmia   r7, {r0-r3}
    stmia   r7, {r0-r3}
    stmia   r7, {r0-r3}
    stmia   r7, {r0-r3}
    stmia   r7, {r0-r3}
    stmia   r7, {r0-r3}
    stmia   r7, {r0-r3}
    stmia   r7, {r0-r3}
    stmia   r7, {r0-r3}
    stmia   r7, {r0-r3}
    stmia   r7, {r0-r3}
    stmia   r7, {r0-r3}
    stmia   r7, {r0-r3}
    stmia   r7, {r0-r3}
    stmia   r7, {r0-r3}
    stmia   r7, {r0-r3}
    stmia   r7, {r0-r3}
    stmia   r7, {r0-r3}
    stmia   r7, {r0-r3}
    stmia   r7, {r0-r3}
    stmia   r7, {r0-r3}
    stmia   r7, {r0-r3}
    stmia   r7, {r0-r3}
    stmia   r7, {r0-r3}
    stmia   r7, {r0-r3}
    stmia   r7, {r0-r3}
    stmia   r7, {r0-r3}
    stmia   r7, {r0-r3}
    stmia   r7, {r0-r3}
    stmia   r7, {r0-r3}
    stmia   r7, {r0-r3}
    TEND
    @ ---- a_ldm4_ew.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    ldmia   r6, {r0-r3}
    ldmia   r6, {r0-r3}
    ldmia   r6, {r0-r3}
    ldmia   r6, {r0-r3}
    ldmia   r6, {r0-r3}
    ldmia   r6, {r0-r3}
    ldmia   r6, {r0-r3}
    ldmia   r6, {r0-r3}
    TEND
    @ ---- a_ldm4_ew.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    ldmia   r6, {r0-r3}
    ldmia   r6, {r0-r3}
    ldmia   r6, {r0-r3}
    ldmia   r6, {r0-r3}
    ldmia   r6, {r0-r3}
    ldmia   r6, {r0-r3}
    ldmia   r6, {r0-r3}
    ldmia   r6, {r0-r3}
    ldmia   r6, {r0-r3}
    ldmia   r6, {r0-r3}
    ldmia   r6, {r0-r3}
    ldmia   r6, {r0-r3}
    ldmia   r6, {r0-r3}
    ldmia   r6, {r0-r3}
    ldmia   r6, {r0-r3}
    ldmia   r6, {r0-r3}
    ldmia   r6, {r0-r3}
    ldmia   r6, {r0-r3}
    ldmia   r6, {r0-r3}
    ldmia   r6, {r0-r3}
    ldmia   r6, {r0-r3}
    ldmia   r6, {r0-r3}
    ldmia   r6, {r0-r3}
    ldmia   r6, {r0-r3}
    ldmia   r6, {r0-r3}
    ldmia   r6, {r0-r3}
    ldmia   r6, {r0-r3}
    ldmia   r6, {r0-r3}
    ldmia   r6, {r0-r3}
    ldmia   r6, {r0-r3}
    ldmia   r6, {r0-r3}
    ldmia   r6, {r0-r3}
    ldmia   r6, {r0-r3}
    ldmia   r6, {r0-r3}
    ldmia   r6, {r0-r3}
    ldmia   r6, {r0-r3}
    ldmia   r6, {r0-r3}
    ldmia   r6, {r0-r3}
    ldmia   r6, {r0-r3}
    ldmia   r6, {r0-r3}
    TEND
    @ ---- a_ldm4_rom.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    ldmia   r9, {r0-r3}
    ldmia   r9, {r0-r3}
    ldmia   r9, {r0-r3}
    ldmia   r9, {r0-r3}
    ldmia   r9, {r0-r3}
    ldmia   r9, {r0-r3}
    ldmia   r9, {r0-r3}
    ldmia   r9, {r0-r3}
    TEND
    @ ---- a_ldm4_rom.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    ldmia   r9, {r0-r3}
    ldmia   r9, {r0-r3}
    ldmia   r9, {r0-r3}
    ldmia   r9, {r0-r3}
    ldmia   r9, {r0-r3}
    ldmia   r9, {r0-r3}
    ldmia   r9, {r0-r3}
    ldmia   r9, {r0-r3}
    ldmia   r9, {r0-r3}
    ldmia   r9, {r0-r3}
    ldmia   r9, {r0-r3}
    ldmia   r9, {r0-r3}
    ldmia   r9, {r0-r3}
    ldmia   r9, {r0-r3}
    ldmia   r9, {r0-r3}
    ldmia   r9, {r0-r3}
    ldmia   r9, {r0-r3}
    ldmia   r9, {r0-r3}
    ldmia   r9, {r0-r3}
    ldmia   r9, {r0-r3}
    ldmia   r9, {r0-r3}
    ldmia   r9, {r0-r3}
    ldmia   r9, {r0-r3}
    ldmia   r9, {r0-r3}
    ldmia   r9, {r0-r3}
    ldmia   r9, {r0-r3}
    ldmia   r9, {r0-r3}
    ldmia   r9, {r0-r3}
    ldmia   r9, {r0-r3}
    ldmia   r9, {r0-r3}
    ldmia   r9, {r0-r3}
    ldmia   r9, {r0-r3}
    ldmia   r9, {r0-r3}
    ldmia   r9, {r0-r3}
    ldmia   r9, {r0-r3}
    ldmia   r9, {r0-r3}
    ldmia   r9, {r0-r3}
    ldmia   r9, {r0-r3}
    ldmia   r9, {r0-r3}
    ldmia   r9, {r0-r3}
    TEND
    @ ---- a_ldrsh_iw.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    ldrsh   r0, [r7]
    ldrsh   r0, [r7]
    ldrsh   r0, [r7]
    ldrsh   r0, [r7]
    ldrsh   r0, [r7]
    ldrsh   r0, [r7]
    ldrsh   r0, [r7]
    ldrsh   r0, [r7]
    TEND
    @ ---- a_ldrsh_iw.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    ldrsh   r0, [r7]
    ldrsh   r0, [r7]
    ldrsh   r0, [r7]
    ldrsh   r0, [r7]
    ldrsh   r0, [r7]
    ldrsh   r0, [r7]
    ldrsh   r0, [r7]
    ldrsh   r0, [r7]
    ldrsh   r0, [r7]
    ldrsh   r0, [r7]
    ldrsh   r0, [r7]
    ldrsh   r0, [r7]
    ldrsh   r0, [r7]
    ldrsh   r0, [r7]
    ldrsh   r0, [r7]
    ldrsh   r0, [r7]
    ldrsh   r0, [r7]
    ldrsh   r0, [r7]
    ldrsh   r0, [r7]
    ldrsh   r0, [r7]
    ldrsh   r0, [r7]
    ldrsh   r0, [r7]
    ldrsh   r0, [r7]
    ldrsh   r0, [r7]
    ldrsh   r0, [r7]
    ldrsh   r0, [r7]
    ldrsh   r0, [r7]
    ldrsh   r0, [r7]
    ldrsh   r0, [r7]
    ldrsh   r0, [r7]
    ldrsh   r0, [r7]
    ldrsh   r0, [r7]
    ldrsh   r0, [r7]
    ldrsh   r0, [r7]
    ldrsh   r0, [r7]
    ldrsh   r0, [r7]
    ldrsh   r0, [r7]
    ldrsh   r0, [r7]
    ldrsh   r0, [r7]
    ldrsh   r0, [r7]
    TEND
    @ ---- a_swp_iw.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    swp     r0, r0, [r7]
    swp     r0, r0, [r7]
    swp     r0, r0, [r7]
    swp     r0, r0, [r7]
    swp     r0, r0, [r7]
    swp     r0, r0, [r7]
    swp     r0, r0, [r7]
    swp     r0, r0, [r7]
    TEND
    @ ---- a_swp_iw.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    swp     r0, r0, [r7]
    swp     r0, r0, [r7]
    swp     r0, r0, [r7]
    swp     r0, r0, [r7]
    swp     r0, r0, [r7]
    swp     r0, r0, [r7]
    swp     r0, r0, [r7]
    swp     r0, r0, [r7]
    swp     r0, r0, [r7]
    swp     r0, r0, [r7]
    swp     r0, r0, [r7]
    swp     r0, r0, [r7]
    swp     r0, r0, [r7]
    swp     r0, r0, [r7]
    swp     r0, r0, [r7]
    swp     r0, r0, [r7]
    swp     r0, r0, [r7]
    swp     r0, r0, [r7]
    swp     r0, r0, [r7]
    swp     r0, r0, [r7]
    swp     r0, r0, [r7]
    swp     r0, r0, [r7]
    swp     r0, r0, [r7]
    swp     r0, r0, [r7]
    swp     r0, r0, [r7]
    swp     r0, r0, [r7]
    swp     r0, r0, [r7]
    swp     r0, r0, [r7]
    swp     r0, r0, [r7]
    swp     r0, r0, [r7]
    swp     r0, r0, [r7]
    swp     r0, r0, [r7]
    swp     r0, r0, [r7]
    swp     r0, r0, [r7]
    swp     r0, r0, [r7]
    swp     r0, r0, [r7]
    swp     r0, r0, [r7]
    swp     r0, r0, [r7]
    swp     r0, r0, [r7]
    swp     r0, r0, [r7]
    TEND
    @ ---- v_ldr_vr.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    60
    TSTART
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    TEND
    @ ---- v_ldr_vr.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    60
    TSTART
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    ldr     r0, [r10]
    TEND
    @ ---- v_ldrh_vr.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    60
    TSTART
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    TEND
    @ ---- v_ldrh_vr.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    60
    TSTART
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    ldrh    r0, [r10]
    TEND
    @ ---- v_str_vr.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    60
    TSTART
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    TEND
    @ ---- v_str_vr.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    60
    TSTART
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    str     r0, [r10]
    TEND
    @ ---- v_strh_vr.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    60
    TSTART
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    TEND
    @ ---- v_strh_vr.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    60
    TSTART
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    strh    r0, [r10]
    TEND
    @ ---- v_nop.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    60
    TSTART
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    TEND
    @ ---- v_nop.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    60
    TSTART
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    TEND
    @ ---- v_ldr_iw.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    60
    TSTART
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    TEND
    @ ---- v_ldr_iw.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    60
    TSTART
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    ldr     r0, [r7]
    TEND
    @ ---- v_ldrh_pr.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    mov     r3, #0x05000000
    SYNC    60
    TSTART
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    TEND
    @ ---- v_ldrh_pr.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    mov     r3, #0x05000000
    SYNC    60
    TSTART
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    TEND
    @ ---- v_ldrh_oam.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    mov     r3, #0x07000000
    SYNC    60
    TSTART
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    TEND
    @ ---- v_ldrh_oam.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    mov     r3, #0x07000000
    SYNC    60
    TSTART
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    ldrh    r0, [r3]
    TEND
    @ ---- t_nop.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    add     r0, pc, #1
    bx      r0
.thumb
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, pc
    bx      r0
.arm
    TEND
    @ ---- t_nop.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    add     r0, pc, #1
    bx      r0
.thumb
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, pc
    bx      r0
.arm
    TEND
    @ ---- t_ldr_iw.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    add     r0, pc, #1
    bx      r0
.thumb
    ldr     r1, [r7]
    ldr     r1, [r7]
    ldr     r1, [r7]
    ldr     r1, [r7]
    ldr     r1, [r7]
    ldr     r1, [r7]
    ldr     r1, [r7]
    ldr     r1, [r7]
    mov     r0, pc
    bx      r0
.arm
    TEND
    @ ---- t_ldr_iw.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    add     r0, pc, #1
    bx      r0
.thumb
    ldr     r1, [r7]
    ldr     r1, [r7]
    ldr     r1, [r7]
    ldr     r1, [r7]
    ldr     r1, [r7]
    ldr     r1, [r7]
    ldr     r1, [r7]
    ldr     r1, [r7]
    ldr     r1, [r7]
    ldr     r1, [r7]
    ldr     r1, [r7]
    ldr     r1, [r7]
    ldr     r1, [r7]
    ldr     r1, [r7]
    ldr     r1, [r7]
    ldr     r1, [r7]
    ldr     r1, [r7]
    ldr     r1, [r7]
    ldr     r1, [r7]
    ldr     r1, [r7]
    ldr     r1, [r7]
    ldr     r1, [r7]
    ldr     r1, [r7]
    ldr     r1, [r7]
    ldr     r1, [r7]
    ldr     r1, [r7]
    ldr     r1, [r7]
    ldr     r1, [r7]
    ldr     r1, [r7]
    ldr     r1, [r7]
    ldr     r1, [r7]
    ldr     r1, [r7]
    ldr     r1, [r7]
    ldr     r1, [r7]
    ldr     r1, [r7]
    ldr     r1, [r7]
    ldr     r1, [r7]
    ldr     r1, [r7]
    ldr     r1, [r7]
    ldr     r1, [r7]
    mov     r0, pc
    bx      r0
.arm
    TEND
    @ ---- t_ldrh_iw.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    add     r0, pc, #1
    bx      r0
.thumb
    ldrh    r1, [r7]
    ldrh    r1, [r7]
    ldrh    r1, [r7]
    ldrh    r1, [r7]
    ldrh    r1, [r7]
    ldrh    r1, [r7]
    ldrh    r1, [r7]
    ldrh    r1, [r7]
    mov     r0, pc
    bx      r0
.arm
    TEND
    @ ---- t_ldrh_iw.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    add     r0, pc, #1
    bx      r0
.thumb
    ldrh    r1, [r7]
    ldrh    r1, [r7]
    ldrh    r1, [r7]
    ldrh    r1, [r7]
    ldrh    r1, [r7]
    ldrh    r1, [r7]
    ldrh    r1, [r7]
    ldrh    r1, [r7]
    ldrh    r1, [r7]
    ldrh    r1, [r7]
    ldrh    r1, [r7]
    ldrh    r1, [r7]
    ldrh    r1, [r7]
    ldrh    r1, [r7]
    ldrh    r1, [r7]
    ldrh    r1, [r7]
    ldrh    r1, [r7]
    ldrh    r1, [r7]
    ldrh    r1, [r7]
    ldrh    r1, [r7]
    ldrh    r1, [r7]
    ldrh    r1, [r7]
    ldrh    r1, [r7]
    ldrh    r1, [r7]
    ldrh    r1, [r7]
    ldrh    r1, [r7]
    ldrh    r1, [r7]
    ldrh    r1, [r7]
    ldrh    r1, [r7]
    ldrh    r1, [r7]
    ldrh    r1, [r7]
    ldrh    r1, [r7]
    ldrh    r1, [r7]
    ldrh    r1, [r7]
    ldrh    r1, [r7]
    ldrh    r1, [r7]
    ldrh    r1, [r7]
    ldrh    r1, [r7]
    ldrh    r1, [r7]
    ldrh    r1, [r7]
    mov     r0, pc
    bx      r0
.arm
    TEND
    @ ---- t_ldrb_iw.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    add     r0, pc, #1
    bx      r0
.thumb
    ldrb    r1, [r7]
    ldrb    r1, [r7]
    ldrb    r1, [r7]
    ldrb    r1, [r7]
    ldrb    r1, [r7]
    ldrb    r1, [r7]
    ldrb    r1, [r7]
    ldrb    r1, [r7]
    mov     r0, pc
    bx      r0
.arm
    TEND
    @ ---- t_ldrb_iw.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    add     r0, pc, #1
    bx      r0
.thumb
    ldrb    r1, [r7]
    ldrb    r1, [r7]
    ldrb    r1, [r7]
    ldrb    r1, [r7]
    ldrb    r1, [r7]
    ldrb    r1, [r7]
    ldrb    r1, [r7]
    ldrb    r1, [r7]
    ldrb    r1, [r7]
    ldrb    r1, [r7]
    ldrb    r1, [r7]
    ldrb    r1, [r7]
    ldrb    r1, [r7]
    ldrb    r1, [r7]
    ldrb    r1, [r7]
    ldrb    r1, [r7]
    ldrb    r1, [r7]
    ldrb    r1, [r7]
    ldrb    r1, [r7]
    ldrb    r1, [r7]
    ldrb    r1, [r7]
    ldrb    r1, [r7]
    ldrb    r1, [r7]
    ldrb    r1, [r7]
    ldrb    r1, [r7]
    ldrb    r1, [r7]
    ldrb    r1, [r7]
    ldrb    r1, [r7]
    ldrb    r1, [r7]
    ldrb    r1, [r7]
    ldrb    r1, [r7]
    ldrb    r1, [r7]
    ldrb    r1, [r7]
    ldrb    r1, [r7]
    ldrb    r1, [r7]
    ldrb    r1, [r7]
    ldrb    r1, [r7]
    ldrb    r1, [r7]
    ldrb    r1, [r7]
    ldrb    r1, [r7]
    mov     r0, pc
    bx      r0
.arm
    TEND
    @ ---- t_str_iw.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    add     r0, pc, #1
    bx      r0
.thumb
    str     r1, [r7]
    str     r1, [r7]
    str     r1, [r7]
    str     r1, [r7]
    str     r1, [r7]
    str     r1, [r7]
    str     r1, [r7]
    str     r1, [r7]
    mov     r0, pc
    bx      r0
.arm
    TEND
    @ ---- t_str_iw.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    add     r0, pc, #1
    bx      r0
.thumb
    str     r1, [r7]
    str     r1, [r7]
    str     r1, [r7]
    str     r1, [r7]
    str     r1, [r7]
    str     r1, [r7]
    str     r1, [r7]
    str     r1, [r7]
    str     r1, [r7]
    str     r1, [r7]
    str     r1, [r7]
    str     r1, [r7]
    str     r1, [r7]
    str     r1, [r7]
    str     r1, [r7]
    str     r1, [r7]
    str     r1, [r7]
    str     r1, [r7]
    str     r1, [r7]
    str     r1, [r7]
    str     r1, [r7]
    str     r1, [r7]
    str     r1, [r7]
    str     r1, [r7]
    str     r1, [r7]
    str     r1, [r7]
    str     r1, [r7]
    str     r1, [r7]
    str     r1, [r7]
    str     r1, [r7]
    str     r1, [r7]
    str     r1, [r7]
    str     r1, [r7]
    str     r1, [r7]
    str     r1, [r7]
    str     r1, [r7]
    str     r1, [r7]
    str     r1, [r7]
    str     r1, [r7]
    str     r1, [r7]
    mov     r0, pc
    bx      r0
.arm
    TEND
    @ ---- t_strh_iw.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    add     r0, pc, #1
    bx      r0
.thumb
    strh    r1, [r7]
    strh    r1, [r7]
    strh    r1, [r7]
    strh    r1, [r7]
    strh    r1, [r7]
    strh    r1, [r7]
    strh    r1, [r7]
    strh    r1, [r7]
    mov     r0, pc
    bx      r0
.arm
    TEND
    @ ---- t_strh_iw.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    add     r0, pc, #1
    bx      r0
.thumb
    strh    r1, [r7]
    strh    r1, [r7]
    strh    r1, [r7]
    strh    r1, [r7]
    strh    r1, [r7]
    strh    r1, [r7]
    strh    r1, [r7]
    strh    r1, [r7]
    strh    r1, [r7]
    strh    r1, [r7]
    strh    r1, [r7]
    strh    r1, [r7]
    strh    r1, [r7]
    strh    r1, [r7]
    strh    r1, [r7]
    strh    r1, [r7]
    strh    r1, [r7]
    strh    r1, [r7]
    strh    r1, [r7]
    strh    r1, [r7]
    strh    r1, [r7]
    strh    r1, [r7]
    strh    r1, [r7]
    strh    r1, [r7]
    strh    r1, [r7]
    strh    r1, [r7]
    strh    r1, [r7]
    strh    r1, [r7]
    strh    r1, [r7]
    strh    r1, [r7]
    strh    r1, [r7]
    strh    r1, [r7]
    strh    r1, [r7]
    strh    r1, [r7]
    strh    r1, [r7]
    strh    r1, [r7]
    strh    r1, [r7]
    strh    r1, [r7]
    strh    r1, [r7]
    strh    r1, [r7]
    mov     r0, pc
    bx      r0
.arm
    TEND
    @ ---- t_ldr_ew.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    add     r0, pc, #1
    bx      r0
.thumb
    ldr     r1, [r6]
    ldr     r1, [r6]
    ldr     r1, [r6]
    ldr     r1, [r6]
    ldr     r1, [r6]
    ldr     r1, [r6]
    ldr     r1, [r6]
    ldr     r1, [r6]
    mov     r0, pc
    bx      r0
.arm
    TEND
    @ ---- t_ldr_ew.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    add     r0, pc, #1
    bx      r0
.thumb
    ldr     r1, [r6]
    ldr     r1, [r6]
    ldr     r1, [r6]
    ldr     r1, [r6]
    ldr     r1, [r6]
    ldr     r1, [r6]
    ldr     r1, [r6]
    ldr     r1, [r6]
    ldr     r1, [r6]
    ldr     r1, [r6]
    ldr     r1, [r6]
    ldr     r1, [r6]
    ldr     r1, [r6]
    ldr     r1, [r6]
    ldr     r1, [r6]
    ldr     r1, [r6]
    ldr     r1, [r6]
    ldr     r1, [r6]
    ldr     r1, [r6]
    ldr     r1, [r6]
    ldr     r1, [r6]
    ldr     r1, [r6]
    ldr     r1, [r6]
    ldr     r1, [r6]
    ldr     r1, [r6]
    ldr     r1, [r6]
    ldr     r1, [r6]
    ldr     r1, [r6]
    ldr     r1, [r6]
    ldr     r1, [r6]
    ldr     r1, [r6]
    ldr     r1, [r6]
    ldr     r1, [r6]
    ldr     r1, [r6]
    ldr     r1, [r6]
    ldr     r1, [r6]
    ldr     r1, [r6]
    ldr     r1, [r6]
    ldr     r1, [r6]
    ldr     r1, [r6]
    mov     r0, pc
    bx      r0
.arm
    TEND
    @ ---- t_str_ew.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    add     r0, pc, #1
    bx      r0
.thumb
    str     r1, [r6]
    str     r1, [r6]
    str     r1, [r6]
    str     r1, [r6]
    str     r1, [r6]
    str     r1, [r6]
    str     r1, [r6]
    str     r1, [r6]
    mov     r0, pc
    bx      r0
.arm
    TEND
    @ ---- t_str_ew.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    add     r0, pc, #1
    bx      r0
.thumb
    str     r1, [r6]
    str     r1, [r6]
    str     r1, [r6]
    str     r1, [r6]
    str     r1, [r6]
    str     r1, [r6]
    str     r1, [r6]
    str     r1, [r6]
    str     r1, [r6]
    str     r1, [r6]
    str     r1, [r6]
    str     r1, [r6]
    str     r1, [r6]
    str     r1, [r6]
    str     r1, [r6]
    str     r1, [r6]
    str     r1, [r6]
    str     r1, [r6]
    str     r1, [r6]
    str     r1, [r6]
    str     r1, [r6]
    str     r1, [r6]
    str     r1, [r6]
    str     r1, [r6]
    str     r1, [r6]
    str     r1, [r6]
    str     r1, [r6]
    str     r1, [r6]
    str     r1, [r6]
    str     r1, [r6]
    str     r1, [r6]
    str     r1, [r6]
    str     r1, [r6]
    str     r1, [r6]
    str     r1, [r6]
    str     r1, [r6]
    str     r1, [r6]
    str     r1, [r6]
    str     r1, [r6]
    str     r1, [r6]
    mov     r0, pc
    bx      r0
.arm
    TEND
    @ ---- t_ldrh_vr.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    mov     r3, #0x06000000
    SYNC    162
    TSTART
    add     r0, pc, #1
    bx      r0
.thumb
    ldrh    r1, [r3]
    ldrh    r1, [r3]
    ldrh    r1, [r3]
    ldrh    r1, [r3]
    ldrh    r1, [r3]
    ldrh    r1, [r3]
    ldrh    r1, [r3]
    ldrh    r1, [r3]
    mov     r0, pc
    bx      r0
.arm
    TEND
    @ ---- t_ldrh_vr.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    mov     r3, #0x06000000
    SYNC    162
    TSTART
    add     r0, pc, #1
    bx      r0
.thumb
    ldrh    r1, [r3]
    ldrh    r1, [r3]
    ldrh    r1, [r3]
    ldrh    r1, [r3]
    ldrh    r1, [r3]
    ldrh    r1, [r3]
    ldrh    r1, [r3]
    ldrh    r1, [r3]
    ldrh    r1, [r3]
    ldrh    r1, [r3]
    ldrh    r1, [r3]
    ldrh    r1, [r3]
    ldrh    r1, [r3]
    ldrh    r1, [r3]
    ldrh    r1, [r3]
    ldrh    r1, [r3]
    ldrh    r1, [r3]
    ldrh    r1, [r3]
    ldrh    r1, [r3]
    ldrh    r1, [r3]
    ldrh    r1, [r3]
    ldrh    r1, [r3]
    ldrh    r1, [r3]
    ldrh    r1, [r3]
    ldrh    r1, [r3]
    ldrh    r1, [r3]
    ldrh    r1, [r3]
    ldrh    r1, [r3]
    ldrh    r1, [r3]
    ldrh    r1, [r3]
    ldrh    r1, [r3]
    ldrh    r1, [r3]
    ldrh    r1, [r3]
    ldrh    r1, [r3]
    ldrh    r1, [r3]
    ldrh    r1, [r3]
    ldrh    r1, [r3]
    ldrh    r1, [r3]
    ldrh    r1, [r3]
    ldrh    r1, [r3]
    mov     r0, pc
    bx      r0
.arm
    TEND
    @ ---- t_b.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    add     r0, pc, #1
    bx      r0
.thumb
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    mov     r0, pc
    bx      r0
.arm
    TEND
    @ ---- t_b.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    add     r0, pc, #1
    bx      r0
.thumb
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    b       1f
1:
    mov     r0, pc
    bx      r0
.arm
    TEND
    @ ---- t_mul1.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    mov     r1, #1
    mov     r2, #1
    SYNC    162
    TSTART
    add     r0, pc, #1
    bx      r0
.thumb
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mov     r0, pc
    bx      r0
.arm
    TEND
    @ ---- t_mul1.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    mov     r1, #1
    mov     r2, #1
    SYNC    162
    TSTART
    add     r0, pc, #1
    bx      r0
.thumb
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mov     r0, pc
    bx      r0
.arm
    TEND
    @ ---- t_muln.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    mvn     r1, #0
    mov     r2, #1
    SYNC    162
    TSTART
    add     r0, pc, #1
    bx      r0
.thumb
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mov     r0, pc
    bx      r0
.arm
    TEND
    @ ---- t_muln.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    mvn     r1, #0
    mov     r2, #1
    SYNC    162
    TSTART
    add     r0, pc, #1
    bx      r0
.thumb
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mov     r0, pc
    bx      r0
.arm
    TEND
    @ ---- t_mulr.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    mov     r1, #1
    mvn     r2, #0
    SYNC    162
    TSTART
    add     r0, pc, #1
    bx      r0
.thumb
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mov     r0, pc
    bx      r0
.arm
    TEND
    @ ---- t_mulr.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    mov     r1, #1
    mvn     r2, #0
    SYNC    162
    TSTART
    add     r0, pc, #1
    bx      r0
.thumb
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mul     r1, r2
    mov     r0, pc
    bx      r0
.arm
    TEND
    @ ---- t_ldm.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    add     r0, pc, #1
    bx      r0
.thumb
    ldmia   r7!, {r0,r2,r3}
    sub     r7, #12
    ldmia   r7!, {r0,r2,r3}
    sub     r7, #12
    ldmia   r7!, {r0,r2,r3}
    sub     r7, #12
    ldmia   r7!, {r0,r2,r3}
    sub     r7, #12
    ldmia   r7!, {r0,r2,r3}
    sub     r7, #12
    ldmia   r7!, {r0,r2,r3}
    sub     r7, #12
    ldmia   r7!, {r0,r2,r3}
    sub     r7, #12
    ldmia   r7!, {r0,r2,r3}
    sub     r7, #12
    mov     r0, pc
    bx      r0
.arm
    TEND
    @ ---- t_ldm.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    add     r0, pc, #1
    bx      r0
.thumb
    ldmia   r7!, {r0,r2,r3}
    sub     r7, #12
    ldmia   r7!, {r0,r2,r3}
    sub     r7, #12
    ldmia   r7!, {r0,r2,r3}
    sub     r7, #12
    ldmia   r7!, {r0,r2,r3}
    sub     r7, #12
    ldmia   r7!, {r0,r2,r3}
    sub     r7, #12
    ldmia   r7!, {r0,r2,r3}
    sub     r7, #12
    ldmia   r7!, {r0,r2,r3}
    sub     r7, #12
    ldmia   r7!, {r0,r2,r3}
    sub     r7, #12
    ldmia   r7!, {r0,r2,r3}
    sub     r7, #12
    ldmia   r7!, {r0,r2,r3}
    sub     r7, #12
    ldmia   r7!, {r0,r2,r3}
    sub     r7, #12
    ldmia   r7!, {r0,r2,r3}
    sub     r7, #12
    ldmia   r7!, {r0,r2,r3}
    sub     r7, #12
    ldmia   r7!, {r0,r2,r3}
    sub     r7, #12
    ldmia   r7!, {r0,r2,r3}
    sub     r7, #12
    ldmia   r7!, {r0,r2,r3}
    sub     r7, #12
    ldmia   r7!, {r0,r2,r3}
    sub     r7, #12
    ldmia   r7!, {r0,r2,r3}
    sub     r7, #12
    ldmia   r7!, {r0,r2,r3}
    sub     r7, #12
    ldmia   r7!, {r0,r2,r3}
    sub     r7, #12
    ldmia   r7!, {r0,r2,r3}
    sub     r7, #12
    ldmia   r7!, {r0,r2,r3}
    sub     r7, #12
    ldmia   r7!, {r0,r2,r3}
    sub     r7, #12
    ldmia   r7!, {r0,r2,r3}
    sub     r7, #12
    ldmia   r7!, {r0,r2,r3}
    sub     r7, #12
    ldmia   r7!, {r0,r2,r3}
    sub     r7, #12
    ldmia   r7!, {r0,r2,r3}
    sub     r7, #12
    ldmia   r7!, {r0,r2,r3}
    sub     r7, #12
    ldmia   r7!, {r0,r2,r3}
    sub     r7, #12
    ldmia   r7!, {r0,r2,r3}
    sub     r7, #12
    ldmia   r7!, {r0,r2,r3}
    sub     r7, #12
    ldmia   r7!, {r0,r2,r3}
    sub     r7, #12
    ldmia   r7!, {r0,r2,r3}
    sub     r7, #12
    ldmia   r7!, {r0,r2,r3}
    sub     r7, #12
    ldmia   r7!, {r0,r2,r3}
    sub     r7, #12
    ldmia   r7!, {r0,r2,r3}
    sub     r7, #12
    ldmia   r7!, {r0,r2,r3}
    sub     r7, #12
    ldmia   r7!, {r0,r2,r3}
    sub     r7, #12
    ldmia   r7!, {r0,r2,r3}
    sub     r7, #12
    ldmia   r7!, {r0,r2,r3}
    sub     r7, #12
    mov     r0, pc
    bx      r0
.arm
    TEND
    @ ---- t_push.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    add     r0, pc, #1
    bx      r0
.thumb
    push    {r0,r2,r3}
    pop     {r0,r2,r3}
    push    {r0,r2,r3}
    pop     {r0,r2,r3}
    push    {r0,r2,r3}
    pop     {r0,r2,r3}
    push    {r0,r2,r3}
    pop     {r0,r2,r3}
    push    {r0,r2,r3}
    pop     {r0,r2,r3}
    push    {r0,r2,r3}
    pop     {r0,r2,r3}
    push    {r0,r2,r3}
    pop     {r0,r2,r3}
    push    {r0,r2,r3}
    pop     {r0,r2,r3}
    mov     r0, pc
    bx      r0
.arm
    TEND
    @ ---- t_push.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    add     r0, pc, #1
    bx      r0
.thumb
    push    {r0,r2,r3}
    pop     {r0,r2,r3}
    push    {r0,r2,r3}
    pop     {r0,r2,r3}
    push    {r0,r2,r3}
    pop     {r0,r2,r3}
    push    {r0,r2,r3}
    pop     {r0,r2,r3}
    push    {r0,r2,r3}
    pop     {r0,r2,r3}
    push    {r0,r2,r3}
    pop     {r0,r2,r3}
    push    {r0,r2,r3}
    pop     {r0,r2,r3}
    push    {r0,r2,r3}
    pop     {r0,r2,r3}
    push    {r0,r2,r3}
    pop     {r0,r2,r3}
    push    {r0,r2,r3}
    pop     {r0,r2,r3}
    push    {r0,r2,r3}
    pop     {r0,r2,r3}
    push    {r0,r2,r3}
    pop     {r0,r2,r3}
    push    {r0,r2,r3}
    pop     {r0,r2,r3}
    push    {r0,r2,r3}
    pop     {r0,r2,r3}
    push    {r0,r2,r3}
    pop     {r0,r2,r3}
    push    {r0,r2,r3}
    pop     {r0,r2,r3}
    push    {r0,r2,r3}
    pop     {r0,r2,r3}
    push    {r0,r2,r3}
    pop     {r0,r2,r3}
    push    {r0,r2,r3}
    pop     {r0,r2,r3}
    push    {r0,r2,r3}
    pop     {r0,r2,r3}
    push    {r0,r2,r3}
    pop     {r0,r2,r3}
    push    {r0,r2,r3}
    pop     {r0,r2,r3}
    push    {r0,r2,r3}
    pop     {r0,r2,r3}
    push    {r0,r2,r3}
    pop     {r0,r2,r3}
    push    {r0,r2,r3}
    pop     {r0,r2,r3}
    push    {r0,r2,r3}
    pop     {r0,r2,r3}
    push    {r0,r2,r3}
    pop     {r0,r2,r3}
    push    {r0,r2,r3}
    pop     {r0,r2,r3}
    push    {r0,r2,r3}
    pop     {r0,r2,r3}
    push    {r0,r2,r3}
    pop     {r0,r2,r3}
    push    {r0,r2,r3}
    pop     {r0,r2,r3}
    push    {r0,r2,r3}
    pop     {r0,r2,r3}
    push    {r0,r2,r3}
    pop     {r0,r2,r3}
    push    {r0,r2,r3}
    pop     {r0,r2,r3}
    push    {r0,r2,r3}
    pop     {r0,r2,r3}
    push    {r0,r2,r3}
    pop     {r0,r2,r3}
    push    {r0,r2,r3}
    pop     {r0,r2,r3}
    push    {r0,r2,r3}
    pop     {r0,r2,r3}
    push    {r0,r2,r3}
    pop     {r0,r2,r3}
    push    {r0,r2,r3}
    pop     {r0,r2,r3}
    mov     r0, pc
    bx      r0
.arm
    TEND
    @ ---- t_bl.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    add     r0, pc, #1
    bx      r0
.thumb
    bl      1f
    b       2f
1:  bx      lr
2:
    bl      1f
    b       2f
1:  bx      lr
2:
    bl      1f
    b       2f
1:  bx      lr
2:
    bl      1f
    b       2f
1:  bx      lr
2:
    bl      1f
    b       2f
1:  bx      lr
2:
    bl      1f
    b       2f
1:  bx      lr
2:
    bl      1f
    b       2f
1:  bx      lr
2:
    bl      1f
    b       2f
1:  bx      lr
2:
    mov     r0, pc
    bx      r0
.arm
    TEND
    @ ---- t_bl.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    add     r0, pc, #1
    bx      r0
.thumb
    bl      1f
    b       2f
1:  bx      lr
2:
    bl      1f
    b       2f
1:  bx      lr
2:
    bl      1f
    b       2f
1:  bx      lr
2:
    bl      1f
    b       2f
1:  bx      lr
2:
    bl      1f
    b       2f
1:  bx      lr
2:
    bl      1f
    b       2f
1:  bx      lr
2:
    bl      1f
    b       2f
1:  bx      lr
2:
    bl      1f
    b       2f
1:  bx      lr
2:
    bl      1f
    b       2f
1:  bx      lr
2:
    bl      1f
    b       2f
1:  bx      lr
2:
    bl      1f
    b       2f
1:  bx      lr
2:
    bl      1f
    b       2f
1:  bx      lr
2:
    bl      1f
    b       2f
1:  bx      lr
2:
    bl      1f
    b       2f
1:  bx      lr
2:
    bl      1f
    b       2f
1:  bx      lr
2:
    bl      1f
    b       2f
1:  bx      lr
2:
    bl      1f
    b       2f
1:  bx      lr
2:
    bl      1f
    b       2f
1:  bx      lr
2:
    bl      1f
    b       2f
1:  bx      lr
2:
    bl      1f
    b       2f
1:  bx      lr
2:
    bl      1f
    b       2f
1:  bx      lr
2:
    bl      1f
    b       2f
1:  bx      lr
2:
    bl      1f
    b       2f
1:  bx      lr
2:
    bl      1f
    b       2f
1:  bx      lr
2:
    bl      1f
    b       2f
1:  bx      lr
2:
    bl      1f
    b       2f
1:  bx      lr
2:
    bl      1f
    b       2f
1:  bx      lr
2:
    bl      1f
    b       2f
1:  bx      lr
2:
    bl      1f
    b       2f
1:  bx      lr
2:
    bl      1f
    b       2f
1:  bx      lr
2:
    bl      1f
    b       2f
1:  bx      lr
2:
    bl      1f
    b       2f
1:  bx      lr
2:
    bl      1f
    b       2f
1:  bx      lr
2:
    bl      1f
    b       2f
1:  bx      lr
2:
    bl      1f
    b       2f
1:  bx      lr
2:
    bl      1f
    b       2f
1:  bx      lr
2:
    bl      1f
    b       2f
1:  bx      lr
2:
    bl      1f
    b       2f
1:  bx      lr
2:
    bl      1f
    b       2f
1:  bx      lr
2:
    bl      1f
    b       2f
1:  bx      lr
2:
    mov     r0, pc
    bx      r0
.arm
    TEND
    @ ---- t_bne_taken.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    mov     r1, #1
    SYNC    162
    TSTART
    add     r0, pc, #1
    bx      r0
.thumb
    cmp     r1, r1
    bne     1f
    b       1f
1:
    cmp     r1, r1
    bne     1f
    b       1f
1:
    cmp     r1, r1
    bne     1f
    b       1f
1:
    cmp     r1, r1
    bne     1f
    b       1f
1:
    cmp     r1, r1
    bne     1f
    b       1f
1:
    cmp     r1, r1
    bne     1f
    b       1f
1:
    cmp     r1, r1
    bne     1f
    b       1f
1:
    cmp     r1, r1
    bne     1f
    b       1f
1:
    mov     r0, pc
    bx      r0
.arm
    TEND
    @ ---- t_bne_taken.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    mov     r1, #1
    SYNC    162
    TSTART
    add     r0, pc, #1
    bx      r0
.thumb
    cmp     r1, r1
    bne     1f
    b       1f
1:
    cmp     r1, r1
    bne     1f
    b       1f
1:
    cmp     r1, r1
    bne     1f
    b       1f
1:
    cmp     r1, r1
    bne     1f
    b       1f
1:
    cmp     r1, r1
    bne     1f
    b       1f
1:
    cmp     r1, r1
    bne     1f
    b       1f
1:
    cmp     r1, r1
    bne     1f
    b       1f
1:
    cmp     r1, r1
    bne     1f
    b       1f
1:
    cmp     r1, r1
    bne     1f
    b       1f
1:
    cmp     r1, r1
    bne     1f
    b       1f
1:
    cmp     r1, r1
    bne     1f
    b       1f
1:
    cmp     r1, r1
    bne     1f
    b       1f
1:
    cmp     r1, r1
    bne     1f
    b       1f
1:
    cmp     r1, r1
    bne     1f
    b       1f
1:
    cmp     r1, r1
    bne     1f
    b       1f
1:
    cmp     r1, r1
    bne     1f
    b       1f
1:
    cmp     r1, r1
    bne     1f
    b       1f
1:
    cmp     r1, r1
    bne     1f
    b       1f
1:
    cmp     r1, r1
    bne     1f
    b       1f
1:
    cmp     r1, r1
    bne     1f
    b       1f
1:
    cmp     r1, r1
    bne     1f
    b       1f
1:
    cmp     r1, r1
    bne     1f
    b       1f
1:
    cmp     r1, r1
    bne     1f
    b       1f
1:
    cmp     r1, r1
    bne     1f
    b       1f
1:
    cmp     r1, r1
    bne     1f
    b       1f
1:
    cmp     r1, r1
    bne     1f
    b       1f
1:
    cmp     r1, r1
    bne     1f
    b       1f
1:
    cmp     r1, r1
    bne     1f
    b       1f
1:
    cmp     r1, r1
    bne     1f
    b       1f
1:
    cmp     r1, r1
    bne     1f
    b       1f
1:
    cmp     r1, r1
    bne     1f
    b       1f
1:
    cmp     r1, r1
    bne     1f
    b       1f
1:
    cmp     r1, r1
    bne     1f
    b       1f
1:
    cmp     r1, r1
    bne     1f
    b       1f
1:
    cmp     r1, r1
    bne     1f
    b       1f
1:
    cmp     r1, r1
    bne     1f
    b       1f
1:
    cmp     r1, r1
    bne     1f
    b       1f
1:
    cmp     r1, r1
    bne     1f
    b       1f
1:
    cmp     r1, r1
    bne     1f
    b       1f
1:
    cmp     r1, r1
    bne     1f
    b       1f
1:
    mov     r0, pc
    bx      r0
.arm
    TEND
    @ ---- t_bne_skip.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    mov     r1, #1
    SYNC    162
    TSTART
    add     r0, pc, #1
    bx      r0
.thumb
    cmp     r1, r1
    beq     1f
    mov     r0, r0
1:
    cmp     r1, r1
    beq     1f
    mov     r0, r0
1:
    cmp     r1, r1
    beq     1f
    mov     r0, r0
1:
    cmp     r1, r1
    beq     1f
    mov     r0, r0
1:
    cmp     r1, r1
    beq     1f
    mov     r0, r0
1:
    cmp     r1, r1
    beq     1f
    mov     r0, r0
1:
    cmp     r1, r1
    beq     1f
    mov     r0, r0
1:
    cmp     r1, r1
    beq     1f
    mov     r0, r0
1:
    mov     r0, pc
    bx      r0
.arm
    TEND
    @ ---- t_bne_skip.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    mov     r1, #1
    SYNC    162
    TSTART
    add     r0, pc, #1
    bx      r0
.thumb
    cmp     r1, r1
    beq     1f
    mov     r0, r0
1:
    cmp     r1, r1
    beq     1f
    mov     r0, r0
1:
    cmp     r1, r1
    beq     1f
    mov     r0, r0
1:
    cmp     r1, r1
    beq     1f
    mov     r0, r0
1:
    cmp     r1, r1
    beq     1f
    mov     r0, r0
1:
    cmp     r1, r1
    beq     1f
    mov     r0, r0
1:
    cmp     r1, r1
    beq     1f
    mov     r0, r0
1:
    cmp     r1, r1
    beq     1f
    mov     r0, r0
1:
    cmp     r1, r1
    beq     1f
    mov     r0, r0
1:
    cmp     r1, r1
    beq     1f
    mov     r0, r0
1:
    cmp     r1, r1
    beq     1f
    mov     r0, r0
1:
    cmp     r1, r1
    beq     1f
    mov     r0, r0
1:
    cmp     r1, r1
    beq     1f
    mov     r0, r0
1:
    cmp     r1, r1
    beq     1f
    mov     r0, r0
1:
    cmp     r1, r1
    beq     1f
    mov     r0, r0
1:
    cmp     r1, r1
    beq     1f
    mov     r0, r0
1:
    cmp     r1, r1
    beq     1f
    mov     r0, r0
1:
    cmp     r1, r1
    beq     1f
    mov     r0, r0
1:
    cmp     r1, r1
    beq     1f
    mov     r0, r0
1:
    cmp     r1, r1
    beq     1f
    mov     r0, r0
1:
    cmp     r1, r1
    beq     1f
    mov     r0, r0
1:
    cmp     r1, r1
    beq     1f
    mov     r0, r0
1:
    cmp     r1, r1
    beq     1f
    mov     r0, r0
1:
    cmp     r1, r1
    beq     1f
    mov     r0, r0
1:
    cmp     r1, r1
    beq     1f
    mov     r0, r0
1:
    cmp     r1, r1
    beq     1f
    mov     r0, r0
1:
    cmp     r1, r1
    beq     1f
    mov     r0, r0
1:
    cmp     r1, r1
    beq     1f
    mov     r0, r0
1:
    cmp     r1, r1
    beq     1f
    mov     r0, r0
1:
    cmp     r1, r1
    beq     1f
    mov     r0, r0
1:
    cmp     r1, r1
    beq     1f
    mov     r0, r0
1:
    cmp     r1, r1
    beq     1f
    mov     r0, r0
1:
    cmp     r1, r1
    beq     1f
    mov     r0, r0
1:
    cmp     r1, r1
    beq     1f
    mov     r0, r0
1:
    cmp     r1, r1
    beq     1f
    mov     r0, r0
1:
    cmp     r1, r1
    beq     1f
    mov     r0, r0
1:
    cmp     r1, r1
    beq     1f
    mov     r0, r0
1:
    cmp     r1, r1
    beq     1f
    mov     r0, r0
1:
    cmp     r1, r1
    beq     1f
    mov     r0, r0
1:
    cmp     r1, r1
    beq     1f
    mov     r0, r0
1:
    mov     r0, pc
    bx      r0
.arm
    TEND
    @ ---- t_ldrpc.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    add     r0, pc, #1
    bx      r0
.thumb
    ldr     r0, [pc, #0]
    b       1f
    .short  0, 0
1:
    ldr     r0, [pc, #0]
    b       1f
    .short  0, 0
1:
    ldr     r0, [pc, #0]
    b       1f
    .short  0, 0
1:
    ldr     r0, [pc, #0]
    b       1f
    .short  0, 0
1:
    ldr     r0, [pc, #0]
    b       1f
    .short  0, 0
1:
    ldr     r0, [pc, #0]
    b       1f
    .short  0, 0
1:
    ldr     r0, [pc, #0]
    b       1f
    .short  0, 0
1:
    ldr     r0, [pc, #0]
    b       1f
    .short  0, 0
1:
    mov     r0, pc
    bx      r0
.arm
    TEND
    @ ---- t_ldrpc.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    add     r0, pc, #1
    bx      r0
.thumb
    ldr     r0, [pc, #0]
    b       1f
    .short  0, 0
1:
    ldr     r0, [pc, #0]
    b       1f
    .short  0, 0
1:
    ldr     r0, [pc, #0]
    b       1f
    .short  0, 0
1:
    ldr     r0, [pc, #0]
    b       1f
    .short  0, 0
1:
    ldr     r0, [pc, #0]
    b       1f
    .short  0, 0
1:
    ldr     r0, [pc, #0]
    b       1f
    .short  0, 0
1:
    ldr     r0, [pc, #0]
    b       1f
    .short  0, 0
1:
    ldr     r0, [pc, #0]
    b       1f
    .short  0, 0
1:
    ldr     r0, [pc, #0]
    b       1f
    .short  0, 0
1:
    ldr     r0, [pc, #0]
    b       1f
    .short  0, 0
1:
    ldr     r0, [pc, #0]
    b       1f
    .short  0, 0
1:
    ldr     r0, [pc, #0]
    b       1f
    .short  0, 0
1:
    ldr     r0, [pc, #0]
    b       1f
    .short  0, 0
1:
    ldr     r0, [pc, #0]
    b       1f
    .short  0, 0
1:
    ldr     r0, [pc, #0]
    b       1f
    .short  0, 0
1:
    ldr     r0, [pc, #0]
    b       1f
    .short  0, 0
1:
    ldr     r0, [pc, #0]
    b       1f
    .short  0, 0
1:
    ldr     r0, [pc, #0]
    b       1f
    .short  0, 0
1:
    ldr     r0, [pc, #0]
    b       1f
    .short  0, 0
1:
    ldr     r0, [pc, #0]
    b       1f
    .short  0, 0
1:
    ldr     r0, [pc, #0]
    b       1f
    .short  0, 0
1:
    ldr     r0, [pc, #0]
    b       1f
    .short  0, 0
1:
    ldr     r0, [pc, #0]
    b       1f
    .short  0, 0
1:
    ldr     r0, [pc, #0]
    b       1f
    .short  0, 0
1:
    ldr     r0, [pc, #0]
    b       1f
    .short  0, 0
1:
    ldr     r0, [pc, #0]
    b       1f
    .short  0, 0
1:
    ldr     r0, [pc, #0]
    b       1f
    .short  0, 0
1:
    ldr     r0, [pc, #0]
    b       1f
    .short  0, 0
1:
    ldr     r0, [pc, #0]
    b       1f
    .short  0, 0
1:
    ldr     r0, [pc, #0]
    b       1f
    .short  0, 0
1:
    ldr     r0, [pc, #0]
    b       1f
    .short  0, 0
1:
    ldr     r0, [pc, #0]
    b       1f
    .short  0, 0
1:
    ldr     r0, [pc, #0]
    b       1f
    .short  0, 0
1:
    ldr     r0, [pc, #0]
    b       1f
    .short  0, 0
1:
    ldr     r0, [pc, #0]
    b       1f
    .short  0, 0
1:
    ldr     r0, [pc, #0]
    b       1f
    .short  0, 0
1:
    ldr     r0, [pc, #0]
    b       1f
    .short  0, 0
1:
    ldr     r0, [pc, #0]
    b       1f
    .short  0, 0
1:
    ldr     r0, [pc, #0]
    b       1f
    .short  0, 0
1:
    ldr     r0, [pc, #0]
    b       1f
    .short  0, 0
1:
    mov     r0, pc
    bx      r0
.arm
    TEND
    @ ---- t_ldrsp.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    add     r0, pc, #1
    bx      r0
.thumb
    ldr     r0, [sp, #4]
    ldr     r0, [sp, #4]
    ldr     r0, [sp, #4]
    ldr     r0, [sp, #4]
    ldr     r0, [sp, #4]
    ldr     r0, [sp, #4]
    ldr     r0, [sp, #4]
    ldr     r0, [sp, #4]
    mov     r0, pc
    bx      r0
.arm
    TEND
    @ ---- t_ldrsp.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    add     r0, pc, #1
    bx      r0
.thumb
    ldr     r0, [sp, #4]
    ldr     r0, [sp, #4]
    ldr     r0, [sp, #4]
    ldr     r0, [sp, #4]
    ldr     r0, [sp, #4]
    ldr     r0, [sp, #4]
    ldr     r0, [sp, #4]
    ldr     r0, [sp, #4]
    ldr     r0, [sp, #4]
    ldr     r0, [sp, #4]
    ldr     r0, [sp, #4]
    ldr     r0, [sp, #4]
    ldr     r0, [sp, #4]
    ldr     r0, [sp, #4]
    ldr     r0, [sp, #4]
    ldr     r0, [sp, #4]
    ldr     r0, [sp, #4]
    ldr     r0, [sp, #4]
    ldr     r0, [sp, #4]
    ldr     r0, [sp, #4]
    ldr     r0, [sp, #4]
    ldr     r0, [sp, #4]
    ldr     r0, [sp, #4]
    ldr     r0, [sp, #4]
    ldr     r0, [sp, #4]
    ldr     r0, [sp, #4]
    ldr     r0, [sp, #4]
    ldr     r0, [sp, #4]
    ldr     r0, [sp, #4]
    ldr     r0, [sp, #4]
    ldr     r0, [sp, #4]
    ldr     r0, [sp, #4]
    ldr     r0, [sp, #4]
    ldr     r0, [sp, #4]
    ldr     r0, [sp, #4]
    ldr     r0, [sp, #4]
    ldr     r0, [sp, #4]
    ldr     r0, [sp, #4]
    ldr     r0, [sp, #4]
    ldr     r0, [sp, #4]
    mov     r0, pc
    bx      r0
.arm
    TEND
    @ ---- t_strsp.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    add     r0, pc, #1
    bx      r0
.thumb
    str     r0, [sp, #4]
    str     r0, [sp, #4]
    str     r0, [sp, #4]
    str     r0, [sp, #4]
    str     r0, [sp, #4]
    str     r0, [sp, #4]
    str     r0, [sp, #4]
    str     r0, [sp, #4]
    mov     r0, pc
    bx      r0
.arm
    TEND
    @ ---- t_strsp.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    add     r0, pc, #1
    bx      r0
.thumb
    str     r0, [sp, #4]
    str     r0, [sp, #4]
    str     r0, [sp, #4]
    str     r0, [sp, #4]
    str     r0, [sp, #4]
    str     r0, [sp, #4]
    str     r0, [sp, #4]
    str     r0, [sp, #4]
    str     r0, [sp, #4]
    str     r0, [sp, #4]
    str     r0, [sp, #4]
    str     r0, [sp, #4]
    str     r0, [sp, #4]
    str     r0, [sp, #4]
    str     r0, [sp, #4]
    str     r0, [sp, #4]
    str     r0, [sp, #4]
    str     r0, [sp, #4]
    str     r0, [sp, #4]
    str     r0, [sp, #4]
    str     r0, [sp, #4]
    str     r0, [sp, #4]
    str     r0, [sp, #4]
    str     r0, [sp, #4]
    str     r0, [sp, #4]
    str     r0, [sp, #4]
    str     r0, [sp, #4]
    str     r0, [sp, #4]
    str     r0, [sp, #4]
    str     r0, [sp, #4]
    str     r0, [sp, #4]
    str     r0, [sp, #4]
    str     r0, [sp, #4]
    str     r0, [sp, #4]
    str     r0, [sp, #4]
    str     r0, [sp, #4]
    str     r0, [sp, #4]
    str     r0, [sp, #4]
    str     r0, [sp, #4]
    str     r0, [sp, #4]
    mov     r0, pc
    bx      r0
.arm
    TEND
    @ ---- t_ldr_regoff.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    mov     r5, #4
    SYNC    162
    TSTART
    add     r0, pc, #1
    bx      r0
.thumb
    ldr     r0, [r7, r5]
    ldr     r0, [r7, r5]
    ldr     r0, [r7, r5]
    ldr     r0, [r7, r5]
    ldr     r0, [r7, r5]
    ldr     r0, [r7, r5]
    ldr     r0, [r7, r5]
    ldr     r0, [r7, r5]
    mov     r0, pc
    bx      r0
.arm
    TEND
    @ ---- t_ldr_regoff.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    mov     r5, #4
    SYNC    162
    TSTART
    add     r0, pc, #1
    bx      r0
.thumb
    ldr     r0, [r7, r5]
    ldr     r0, [r7, r5]
    ldr     r0, [r7, r5]
    ldr     r0, [r7, r5]
    ldr     r0, [r7, r5]
    ldr     r0, [r7, r5]
    ldr     r0, [r7, r5]
    ldr     r0, [r7, r5]
    ldr     r0, [r7, r5]
    ldr     r0, [r7, r5]
    ldr     r0, [r7, r5]
    ldr     r0, [r7, r5]
    ldr     r0, [r7, r5]
    ldr     r0, [r7, r5]
    ldr     r0, [r7, r5]
    ldr     r0, [r7, r5]
    ldr     r0, [r7, r5]
    ldr     r0, [r7, r5]
    ldr     r0, [r7, r5]
    ldr     r0, [r7, r5]
    ldr     r0, [r7, r5]
    ldr     r0, [r7, r5]
    ldr     r0, [r7, r5]
    ldr     r0, [r7, r5]
    ldr     r0, [r7, r5]
    ldr     r0, [r7, r5]
    ldr     r0, [r7, r5]
    ldr     r0, [r7, r5]
    ldr     r0, [r7, r5]
    ldr     r0, [r7, r5]
    ldr     r0, [r7, r5]
    ldr     r0, [r7, r5]
    ldr     r0, [r7, r5]
    ldr     r0, [r7, r5]
    ldr     r0, [r7, r5]
    ldr     r0, [r7, r5]
    ldr     r0, [r7, r5]
    ldr     r0, [r7, r5]
    ldr     r0, [r7, r5]
    ldr     r0, [r7, r5]
    mov     r0, pc
    bx      r0
.arm
    TEND
    @ ---- t_str_regoff.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    mov     r5, #4
    SYNC    162
    TSTART
    add     r0, pc, #1
    bx      r0
.thumb
    str     r0, [r7, r5]
    str     r0, [r7, r5]
    str     r0, [r7, r5]
    str     r0, [r7, r5]
    str     r0, [r7, r5]
    str     r0, [r7, r5]
    str     r0, [r7, r5]
    str     r0, [r7, r5]
    mov     r0, pc
    bx      r0
.arm
    TEND
    @ ---- t_str_regoff.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    mov     r5, #4
    SYNC    162
    TSTART
    add     r0, pc, #1
    bx      r0
.thumb
    str     r0, [r7, r5]
    str     r0, [r7, r5]
    str     r0, [r7, r5]
    str     r0, [r7, r5]
    str     r0, [r7, r5]
    str     r0, [r7, r5]
    str     r0, [r7, r5]
    str     r0, [r7, r5]
    str     r0, [r7, r5]
    str     r0, [r7, r5]
    str     r0, [r7, r5]
    str     r0, [r7, r5]
    str     r0, [r7, r5]
    str     r0, [r7, r5]
    str     r0, [r7, r5]
    str     r0, [r7, r5]
    str     r0, [r7, r5]
    str     r0, [r7, r5]
    str     r0, [r7, r5]
    str     r0, [r7, r5]
    str     r0, [r7, r5]
    str     r0, [r7, r5]
    str     r0, [r7, r5]
    str     r0, [r7, r5]
    str     r0, [r7, r5]
    str     r0, [r7, r5]
    str     r0, [r7, r5]
    str     r0, [r7, r5]
    str     r0, [r7, r5]
    str     r0, [r7, r5]
    str     r0, [r7, r5]
    str     r0, [r7, r5]
    str     r0, [r7, r5]
    str     r0, [r7, r5]
    str     r0, [r7, r5]
    str     r0, [r7, r5]
    str     r0, [r7, r5]
    str     r0, [r7, r5]
    str     r0, [r7, r5]
    str     r0, [r7, r5]
    mov     r0, pc
    bx      r0
.arm
    TEND
    @ ---- t_lsl_imm.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    add     r0, pc, #1
    bx      r0
.thumb
    lsl     r0, r0, #3
    lsl     r0, r0, #3
    lsl     r0, r0, #3
    lsl     r0, r0, #3
    lsl     r0, r0, #3
    lsl     r0, r0, #3
    lsl     r0, r0, #3
    lsl     r0, r0, #3
    mov     r0, pc
    bx      r0
.arm
    TEND
    @ ---- t_lsl_imm.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    add     r0, pc, #1
    bx      r0
.thumb
    lsl     r0, r0, #3
    lsl     r0, r0, #3
    lsl     r0, r0, #3
    lsl     r0, r0, #3
    lsl     r0, r0, #3
    lsl     r0, r0, #3
    lsl     r0, r0, #3
    lsl     r0, r0, #3
    lsl     r0, r0, #3
    lsl     r0, r0, #3
    lsl     r0, r0, #3
    lsl     r0, r0, #3
    lsl     r0, r0, #3
    lsl     r0, r0, #3
    lsl     r0, r0, #3
    lsl     r0, r0, #3
    lsl     r0, r0, #3
    lsl     r0, r0, #3
    lsl     r0, r0, #3
    lsl     r0, r0, #3
    lsl     r0, r0, #3
    lsl     r0, r0, #3
    lsl     r0, r0, #3
    lsl     r0, r0, #3
    lsl     r0, r0, #3
    lsl     r0, r0, #3
    lsl     r0, r0, #3
    lsl     r0, r0, #3
    lsl     r0, r0, #3
    lsl     r0, r0, #3
    lsl     r0, r0, #3
    lsl     r0, r0, #3
    lsl     r0, r0, #3
    lsl     r0, r0, #3
    lsl     r0, r0, #3
    lsl     r0, r0, #3
    lsl     r0, r0, #3
    lsl     r0, r0, #3
    lsl     r0, r0, #3
    lsl     r0, r0, #3
    mov     r0, pc
    bx      r0
.arm
    TEND
    @ ---- t_ldrb_reg.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    mov     r5, #4
    SYNC    162
    TSTART
    add     r0, pc, #1
    bx      r0
.thumb
    ldrb    r0, [r7, r5]
    ldrb    r0, [r7, r5]
    ldrb    r0, [r7, r5]
    ldrb    r0, [r7, r5]
    ldrb    r0, [r7, r5]
    ldrb    r0, [r7, r5]
    ldrb    r0, [r7, r5]
    ldrb    r0, [r7, r5]
    mov     r0, pc
    bx      r0
.arm
    TEND
    @ ---- t_ldrb_reg.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    mov     r5, #4
    SYNC    162
    TSTART
    add     r0, pc, #1
    bx      r0
.thumb
    ldrb    r0, [r7, r5]
    ldrb    r0, [r7, r5]
    ldrb    r0, [r7, r5]
    ldrb    r0, [r7, r5]
    ldrb    r0, [r7, r5]
    ldrb    r0, [r7, r5]
    ldrb    r0, [r7, r5]
    ldrb    r0, [r7, r5]
    ldrb    r0, [r7, r5]
    ldrb    r0, [r7, r5]
    ldrb    r0, [r7, r5]
    ldrb    r0, [r7, r5]
    ldrb    r0, [r7, r5]
    ldrb    r0, [r7, r5]
    ldrb    r0, [r7, r5]
    ldrb    r0, [r7, r5]
    ldrb    r0, [r7, r5]
    ldrb    r0, [r7, r5]
    ldrb    r0, [r7, r5]
    ldrb    r0, [r7, r5]
    ldrb    r0, [r7, r5]
    ldrb    r0, [r7, r5]
    ldrb    r0, [r7, r5]
    ldrb    r0, [r7, r5]
    ldrb    r0, [r7, r5]
    ldrb    r0, [r7, r5]
    ldrb    r0, [r7, r5]
    ldrb    r0, [r7, r5]
    ldrb    r0, [r7, r5]
    ldrb    r0, [r7, r5]
    ldrb    r0, [r7, r5]
    ldrb    r0, [r7, r5]
    ldrb    r0, [r7, r5]
    ldrb    r0, [r7, r5]
    ldrb    r0, [r7, r5]
    ldrb    r0, [r7, r5]
    ldrb    r0, [r7, r5]
    ldrb    r0, [r7, r5]
    ldrb    r0, [r7, r5]
    ldrb    r0, [r7, r5]
    mov     r0, pc
    bx      r0
.arm
    TEND
    @ ---- t_pop_bx.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    add     r0, pc, #1
    bx      r0
.thumb
    bl      1f
    b       2f
1:  push    {r1}
    push    {lr}
    pop     {r0}
    pop     {r1}
    bx      r0
2:
    bl      1f
    b       2f
1:  push    {r1}
    push    {lr}
    pop     {r0}
    pop     {r1}
    bx      r0
2:
    bl      1f
    b       2f
1:  push    {r1}
    push    {lr}
    pop     {r0}
    pop     {r1}
    bx      r0
2:
    bl      1f
    b       2f
1:  push    {r1}
    push    {lr}
    pop     {r0}
    pop     {r1}
    bx      r0
2:
    bl      1f
    b       2f
1:  push    {r1}
    push    {lr}
    pop     {r0}
    pop     {r1}
    bx      r0
2:
    bl      1f
    b       2f
1:  push    {r1}
    push    {lr}
    pop     {r0}
    pop     {r1}
    bx      r0
2:
    bl      1f
    b       2f
1:  push    {r1}
    push    {lr}
    pop     {r0}
    pop     {r1}
    bx      r0
2:
    bl      1f
    b       2f
1:  push    {r1}
    push    {lr}
    pop     {r0}
    pop     {r1}
    bx      r0
2:
    mov     r0, pc
    bx      r0
.arm
    TEND
    @ ---- t_pop_bx.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    add     r0, pc, #1
    bx      r0
.thumb
    bl      1f
    b       2f
1:  push    {r1}
    push    {lr}
    pop     {r0}
    pop     {r1}
    bx      r0
2:
    bl      1f
    b       2f
1:  push    {r1}
    push    {lr}
    pop     {r0}
    pop     {r1}
    bx      r0
2:
    bl      1f
    b       2f
1:  push    {r1}
    push    {lr}
    pop     {r0}
    pop     {r1}
    bx      r0
2:
    bl      1f
    b       2f
1:  push    {r1}
    push    {lr}
    pop     {r0}
    pop     {r1}
    bx      r0
2:
    bl      1f
    b       2f
1:  push    {r1}
    push    {lr}
    pop     {r0}
    pop     {r1}
    bx      r0
2:
    bl      1f
    b       2f
1:  push    {r1}
    push    {lr}
    pop     {r0}
    pop     {r1}
    bx      r0
2:
    bl      1f
    b       2f
1:  push    {r1}
    push    {lr}
    pop     {r0}
    pop     {r1}
    bx      r0
2:
    bl      1f
    b       2f
1:  push    {r1}
    push    {lr}
    pop     {r0}
    pop     {r1}
    bx      r0
2:
    bl      1f
    b       2f
1:  push    {r1}
    push    {lr}
    pop     {r0}
    pop     {r1}
    bx      r0
2:
    bl      1f
    b       2f
1:  push    {r1}
    push    {lr}
    pop     {r0}
    pop     {r1}
    bx      r0
2:
    bl      1f
    b       2f
1:  push    {r1}
    push    {lr}
    pop     {r0}
    pop     {r1}
    bx      r0
2:
    bl      1f
    b       2f
1:  push    {r1}
    push    {lr}
    pop     {r0}
    pop     {r1}
    bx      r0
2:
    bl      1f
    b       2f
1:  push    {r1}
    push    {lr}
    pop     {r0}
    pop     {r1}
    bx      r0
2:
    bl      1f
    b       2f
1:  push    {r1}
    push    {lr}
    pop     {r0}
    pop     {r1}
    bx      r0
2:
    bl      1f
    b       2f
1:  push    {r1}
    push    {lr}
    pop     {r0}
    pop     {r1}
    bx      r0
2:
    bl      1f
    b       2f
1:  push    {r1}
    push    {lr}
    pop     {r0}
    pop     {r1}
    bx      r0
2:
    bl      1f
    b       2f
1:  push    {r1}
    push    {lr}
    pop     {r0}
    pop     {r1}
    bx      r0
2:
    bl      1f
    b       2f
1:  push    {r1}
    push    {lr}
    pop     {r0}
    pop     {r1}
    bx      r0
2:
    bl      1f
    b       2f
1:  push    {r1}
    push    {lr}
    pop     {r0}
    pop     {r1}
    bx      r0
2:
    bl      1f
    b       2f
1:  push    {r1}
    push    {lr}
    pop     {r0}
    pop     {r1}
    bx      r0
2:
    bl      1f
    b       2f
1:  push    {r1}
    push    {lr}
    pop     {r0}
    pop     {r1}
    bx      r0
2:
    bl      1f
    b       2f
1:  push    {r1}
    push    {lr}
    pop     {r0}
    pop     {r1}
    bx      r0
2:
    bl      1f
    b       2f
1:  push    {r1}
    push    {lr}
    pop     {r0}
    pop     {r1}
    bx      r0
2:
    bl      1f
    b       2f
1:  push    {r1}
    push    {lr}
    pop     {r0}
    pop     {r1}
    bx      r0
2:
    bl      1f
    b       2f
1:  push    {r1}
    push    {lr}
    pop     {r0}
    pop     {r1}
    bx      r0
2:
    bl      1f
    b       2f
1:  push    {r1}
    push    {lr}
    pop     {r0}
    pop     {r1}
    bx      r0
2:
    bl      1f
    b       2f
1:  push    {r1}
    push    {lr}
    pop     {r0}
    pop     {r1}
    bx      r0
2:
    bl      1f
    b       2f
1:  push    {r1}
    push    {lr}
    pop     {r0}
    pop     {r1}
    bx      r0
2:
    bl      1f
    b       2f
1:  push    {r1}
    push    {lr}
    pop     {r0}
    pop     {r1}
    bx      r0
2:
    bl      1f
    b       2f
1:  push    {r1}
    push    {lr}
    pop     {r0}
    pop     {r1}
    bx      r0
2:
    bl      1f
    b       2f
1:  push    {r1}
    push    {lr}
    pop     {r0}
    pop     {r1}
    bx      r0
2:
    bl      1f
    b       2f
1:  push    {r1}
    push    {lr}
    pop     {r0}
    pop     {r1}
    bx      r0
2:
    bl      1f
    b       2f
1:  push    {r1}
    push    {lr}
    pop     {r0}
    pop     {r1}
    bx      r0
2:
    bl      1f
    b       2f
1:  push    {r1}
    push    {lr}
    pop     {r0}
    pop     {r1}
    bx      r0
2:
    bl      1f
    b       2f
1:  push    {r1}
    push    {lr}
    pop     {r0}
    pop     {r1}
    bx      r0
2:
    bl      1f
    b       2f
1:  push    {r1}
    push    {lr}
    pop     {r0}
    pop     {r1}
    bx      r0
2:
    bl      1f
    b       2f
1:  push    {r1}
    push    {lr}
    pop     {r0}
    pop     {r1}
    bx      r0
2:
    bl      1f
    b       2f
1:  push    {r1}
    push    {lr}
    pop     {r0}
    pop     {r1}
    bx      r0
2:
    bl      1f
    b       2f
1:  push    {r1}
    push    {lr}
    pop     {r0}
    pop     {r1}
    bx      r0
2:
    bl      1f
    b       2f
1:  push    {r1}
    push    {lr}
    pop     {r0}
    pop     {r1}
    bx      r0
2:
    mov     r0, pc
    bx      r0
.arm
    TEND
    @ ---- t_str_ldr_rom.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    mov     r2, #0x08000000
    orr     r2, r2, #0x8000
    SYNC    162
    TSTART
    add     r0, pc, #1
    bx      r0
.thumb
    ldr     r0, [r2]
    str     r0, [r7]
    ldr     r0, [r2]
    str     r0, [r7]
    ldr     r0, [r2]
    str     r0, [r7]
    ldr     r0, [r2]
    str     r0, [r7]
    ldr     r0, [r2]
    str     r0, [r7]
    ldr     r0, [r2]
    str     r0, [r7]
    ldr     r0, [r2]
    str     r0, [r7]
    ldr     r0, [r2]
    str     r0, [r7]
    mov     r0, pc
    bx      r0
.arm
    TEND
    @ ---- t_str_ldr_rom.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    mov     r2, #0x08000000
    orr     r2, r2, #0x8000
    SYNC    162
    TSTART
    add     r0, pc, #1
    bx      r0
.thumb
    ldr     r0, [r2]
    str     r0, [r7]
    ldr     r0, [r2]
    str     r0, [r7]
    ldr     r0, [r2]
    str     r0, [r7]
    ldr     r0, [r2]
    str     r0, [r7]
    ldr     r0, [r2]
    str     r0, [r7]
    ldr     r0, [r2]
    str     r0, [r7]
    ldr     r0, [r2]
    str     r0, [r7]
    ldr     r0, [r2]
    str     r0, [r7]
    ldr     r0, [r2]
    str     r0, [r7]
    ldr     r0, [r2]
    str     r0, [r7]
    ldr     r0, [r2]
    str     r0, [r7]
    ldr     r0, [r2]
    str     r0, [r7]
    ldr     r0, [r2]
    str     r0, [r7]
    ldr     r0, [r2]
    str     r0, [r7]
    ldr     r0, [r2]
    str     r0, [r7]
    ldr     r0, [r2]
    str     r0, [r7]
    ldr     r0, [r2]
    str     r0, [r7]
    ldr     r0, [r2]
    str     r0, [r7]
    ldr     r0, [r2]
    str     r0, [r7]
    ldr     r0, [r2]
    str     r0, [r7]
    ldr     r0, [r2]
    str     r0, [r7]
    ldr     r0, [r2]
    str     r0, [r7]
    ldr     r0, [r2]
    str     r0, [r7]
    ldr     r0, [r2]
    str     r0, [r7]
    ldr     r0, [r2]
    str     r0, [r7]
    ldr     r0, [r2]
    str     r0, [r7]
    ldr     r0, [r2]
    str     r0, [r7]
    ldr     r0, [r2]
    str     r0, [r7]
    ldr     r0, [r2]
    str     r0, [r7]
    ldr     r0, [r2]
    str     r0, [r7]
    ldr     r0, [r2]
    str     r0, [r7]
    ldr     r0, [r2]
    str     r0, [r7]
    ldr     r0, [r2]
    str     r0, [r7]
    ldr     r0, [r2]
    str     r0, [r7]
    ldr     r0, [r2]
    str     r0, [r7]
    ldr     r0, [r2]
    str     r0, [r7]
    ldr     r0, [r2]
    str     r0, [r7]
    ldr     r0, [r2]
    str     r0, [r7]
    ldr     r0, [r2]
    str     r0, [r7]
    ldr     r0, [r2]
    str     r0, [r7]
    mov     r0, pc
    bx      r0
.arm
    TEND
    @ ---- t_addpc.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    add     r0, pc, #1
    bx      r0
.thumb
    add     r0, pc, #4
    mov     r0, r0
    add     r0, pc, #4
    mov     r0, r0
    add     r0, pc, #4
    mov     r0, r0
    add     r0, pc, #4
    mov     r0, r0
    add     r0, pc, #4
    mov     r0, r0
    add     r0, pc, #4
    mov     r0, r0
    add     r0, pc, #4
    mov     r0, r0
    add     r0, pc, #4
    mov     r0, r0
    mov     r0, pc
    bx      r0
.arm
    TEND
    @ ---- t_addpc.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    add     r0, pc, #1
    bx      r0
.thumb
    add     r0, pc, #4
    mov     r0, r0
    add     r0, pc, #4
    mov     r0, r0
    add     r0, pc, #4
    mov     r0, r0
    add     r0, pc, #4
    mov     r0, r0
    add     r0, pc, #4
    mov     r0, r0
    add     r0, pc, #4
    mov     r0, r0
    add     r0, pc, #4
    mov     r0, r0
    add     r0, pc, #4
    mov     r0, r0
    add     r0, pc, #4
    mov     r0, r0
    add     r0, pc, #4
    mov     r0, r0
    add     r0, pc, #4
    mov     r0, r0
    add     r0, pc, #4
    mov     r0, r0
    add     r0, pc, #4
    mov     r0, r0
    add     r0, pc, #4
    mov     r0, r0
    add     r0, pc, #4
    mov     r0, r0
    add     r0, pc, #4
    mov     r0, r0
    add     r0, pc, #4
    mov     r0, r0
    add     r0, pc, #4
    mov     r0, r0
    add     r0, pc, #4
    mov     r0, r0
    add     r0, pc, #4
    mov     r0, r0
    add     r0, pc, #4
    mov     r0, r0
    add     r0, pc, #4
    mov     r0, r0
    add     r0, pc, #4
    mov     r0, r0
    add     r0, pc, #4
    mov     r0, r0
    add     r0, pc, #4
    mov     r0, r0
    add     r0, pc, #4
    mov     r0, r0
    add     r0, pc, #4
    mov     r0, r0
    add     r0, pc, #4
    mov     r0, r0
    add     r0, pc, #4
    mov     r0, r0
    add     r0, pc, #4
    mov     r0, r0
    add     r0, pc, #4
    mov     r0, r0
    add     r0, pc, #4
    mov     r0, r0
    add     r0, pc, #4
    mov     r0, r0
    add     r0, pc, #4
    mov     r0, r0
    add     r0, pc, #4
    mov     r0, r0
    add     r0, pc, #4
    mov     r0, r0
    add     r0, pc, #4
    mov     r0, r0
    add     r0, pc, #4
    mov     r0, r0
    add     r0, pc, #4
    mov     r0, r0
    add     r0, pc, #4
    mov     r0, r0
    mov     r0, pc
    bx      r0
.arm
    TEND
    @ ---- x_nop1.1
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    mov     r0, r0
    TEND
    @ ---- x_nop1.2
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    mov     r0, r0
    mov     r0, r0
    TEND
    @ ---- x_ldr1.1
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    ldr     r0, [r7]
    TEND
    @ ---- x_ldr1.2
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    ldr     r0, [r7]
    ldr     r0, [r7]
    TEND
    @ ---- x_str1.1
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    str     r0, [r7]
    TEND
    @ ---- x_str1.2
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    str     r0, [r7]
    str     r0, [r7]
    TEND
    @ ---- x_nop_ldr.1
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    mov     r0, r0
    ldr     r0, [r7]
    TEND
    @ ---- x_nop_ldr.2
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    mov     r0, r0
    ldr     r0, [r7]
    mov     r0, r0
    ldr     r0, [r7]
    TEND
    @ ---- x_ldr_nop.1
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    ldr     r0, [r7]
    mov     r0, r0
    TEND
    @ ---- x_ldr_nop.2
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    ldr     r0, [r7]
    mov     r0, r0
    ldr     r0, [r7]
    mov     r0, r0
    TEND
    @ ---- x_nop_ldr_nop.1
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    mov     r0, r0
    ldr     r0, [r7]
    mov     r0, r0
    TEND
    @ ---- x_nop_ldr_nop.2
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    mov     r0, r0
    ldr     r0, [r7]
    mov     r0, r0
    mov     r0, r0
    ldr     r0, [r7]
    mov     r0, r0
    TEND
    @ ---- x_b_ldr.1
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    b       1f
1:
    ldr     r0, [r7]
    TEND
    @ ---- x_b_ldr.2
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    b       1f
1:
    ldr     r0, [r7]
    b       1f
1:
    ldr     r0, [r7]
    TEND
    @ ---- x_mul1.1
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    mov     r3, #0xFF
    SYNC    162
    TSTART
    mul     r2, r0, r3
    TEND
    @ ---- x_mul1.2
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    mov     r3, #0xFF
    SYNC    162
    TSTART
    mul     r2, r0, r3
    mul     r2, r0, r3
    TEND
    @ ---- x_ldm1.1
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    ldmia   r7, {r0-r3}
    TEND
    @ ---- x_ldm1.2
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    ldmia   r7, {r0-r3}
    ldmia   r7, {r0-r3}
    TEND
    @ ---- w_str_vr_n1.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    60
    TSTART
    str     r0, [r10]
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    TEND
    @ ---- w_str_vr_n1.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    60
    TSTART
    str     r0, [r10]
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    TEND
    @ ---- w_str_vr_n2.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    60
    TSTART
    str     r0, [r10]
    mov     r0, r0
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    mov     r0, r0
    TEND
    @ ---- w_str_vr_n2.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    60
    TSTART
    str     r0, [r10]
    mov     r0, r0
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    mov     r0, r0
    str     r0, [r10]
    mov     r0, r0
    mov     r0, r0
    TEND
    @ ---- w_strh_vr_n1.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    60
    TSTART
    strh    r0, [r10]
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    TEND
    @ ---- w_strh_vr_n1.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    60
    TSTART
    strh    r0, [r10]
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    TEND
    @ ---- w_strh_vr_n2.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    60
    TSTART
    strh    r0, [r10]
    mov     r0, r0
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    mov     r0, r0
    TEND
    @ ---- w_strh_vr_n2.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    60
    TSTART
    strh    r0, [r10]
    mov     r0, r0
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    mov     r0, r0
    strh    r0, [r10]
    mov     r0, r0
    mov     r0, r0
    TEND
    @ ---- w_strb_vr.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    60
    TSTART
    strb    r0, [r10]
    strb    r0, [r10]
    strb    r0, [r10]
    strb    r0, [r10]
    strb    r0, [r10]
    strb    r0, [r10]
    strb    r0, [r10]
    strb    r0, [r10]
    TEND
    @ ---- w_strb_vr.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    60
    TSTART
    strb    r0, [r10]
    strb    r0, [r10]
    strb    r0, [r10]
    strb    r0, [r10]
    strb    r0, [r10]
    strb    r0, [r10]
    strb    r0, [r10]
    strb    r0, [r10]
    strb    r0, [r10]
    strb    r0, [r10]
    strb    r0, [r10]
    strb    r0, [r10]
    strb    r0, [r10]
    strb    r0, [r10]
    strb    r0, [r10]
    strb    r0, [r10]
    strb    r0, [r10]
    strb    r0, [r10]
    strb    r0, [r10]
    strb    r0, [r10]
    strb    r0, [r10]
    strb    r0, [r10]
    strb    r0, [r10]
    strb    r0, [r10]
    strb    r0, [r10]
    strb    r0, [r10]
    strb    r0, [r10]
    strb    r0, [r10]
    strb    r0, [r10]
    strb    r0, [r10]
    strb    r0, [r10]
    strb    r0, [r10]
    strb    r0, [r10]
    strb    r0, [r10]
    strb    r0, [r10]
    strb    r0, [r10]
    strb    r0, [r10]
    strb    r0, [r10]
    strb    r0, [r10]
    strb    r0, [r10]
    TEND
    @ ---- w_str_pr.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    mov     r3, #0x05000000
    SYNC    60
    TSTART
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    TEND
    @ ---- w_str_pr.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    mov     r3, #0x05000000
    SYNC    60
    TSTART
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    TEND
    @ ---- w_strh_pr.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    mov     r3, #0x05000000
    SYNC    60
    TSTART
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    TEND
    @ ---- w_strh_pr.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    mov     r3, #0x05000000
    SYNC    60
    TSTART
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    TEND
    @ ---- w_strh_oam.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    mov     r3, #0x07000000
    SYNC    60
    TSTART
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    TEND
    @ ---- w_strh_oam.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    mov     r3, #0x07000000
    SYNC    60
    TSTART
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    strh    r0, [r3]
    TEND
    @ ---- w_str_oam.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    mov     r3, #0x07000000
    SYNC    60
    TSTART
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    TEND
    @ ---- w_str_oam.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    mov     r3, #0x07000000
    SYNC    60
    TSTART
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    str     r0, [r3]
    TEND
    @ ---- p_nop_io.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    mov     r0, r0
    ldrh    r2, [r4]
    mov     r0, r0
    ldrh    r2, [r4]
    mov     r0, r0
    ldrh    r2, [r4]
    mov     r0, r0
    ldrh    r2, [r4]
    mov     r0, r0
    ldrh    r2, [r4]
    mov     r0, r0
    ldrh    r2, [r4]
    mov     r0, r0
    ldrh    r2, [r4]
    mov     r0, r0
    ldrh    r2, [r4]
    TEND
    @ ---- p_nop_io.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    mov     r0, r0
    ldrh    r2, [r4]
    mov     r0, r0
    ldrh    r2, [r4]
    mov     r0, r0
    ldrh    r2, [r4]
    mov     r0, r0
    ldrh    r2, [r4]
    mov     r0, r0
    ldrh    r2, [r4]
    mov     r0, r0
    ldrh    r2, [r4]
    mov     r0, r0
    ldrh    r2, [r4]
    mov     r0, r0
    ldrh    r2, [r4]
    mov     r0, r0
    ldrh    r2, [r4]
    mov     r0, r0
    ldrh    r2, [r4]
    mov     r0, r0
    ldrh    r2, [r4]
    mov     r0, r0
    ldrh    r2, [r4]
    mov     r0, r0
    ldrh    r2, [r4]
    mov     r0, r0
    ldrh    r2, [r4]
    mov     r0, r0
    ldrh    r2, [r4]
    mov     r0, r0
    ldrh    r2, [r4]
    mov     r0, r0
    ldrh    r2, [r4]
    mov     r0, r0
    ldrh    r2, [r4]
    mov     r0, r0
    ldrh    r2, [r4]
    mov     r0, r0
    ldrh    r2, [r4]
    mov     r0, r0
    ldrh    r2, [r4]
    mov     r0, r0
    ldrh    r2, [r4]
    mov     r0, r0
    ldrh    r2, [r4]
    mov     r0, r0
    ldrh    r2, [r4]
    mov     r0, r0
    ldrh    r2, [r4]
    mov     r0, r0
    ldrh    r2, [r4]
    mov     r0, r0
    ldrh    r2, [r4]
    mov     r0, r0
    ldrh    r2, [r4]
    mov     r0, r0
    ldrh    r2, [r4]
    mov     r0, r0
    ldrh    r2, [r4]
    mov     r0, r0
    ldrh    r2, [r4]
    mov     r0, r0
    ldrh    r2, [r4]
    mov     r0, r0
    ldrh    r2, [r4]
    mov     r0, r0
    ldrh    r2, [r4]
    mov     r0, r0
    ldrh    r2, [r4]
    mov     r0, r0
    ldrh    r2, [r4]
    mov     r0, r0
    ldrh    r2, [r4]
    mov     r0, r0
    ldrh    r2, [r4]
    mov     r0, r0
    ldrh    r2, [r4]
    mov     r0, r0
    ldrh    r2, [r4]
    TEND
    @ ---- p_ldr_io.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    ldr     r0, [r7]
    ldrh    r2, [r4]
    ldr     r0, [r7]
    ldrh    r2, [r4]
    ldr     r0, [r7]
    ldrh    r2, [r4]
    ldr     r0, [r7]
    ldrh    r2, [r4]
    ldr     r0, [r7]
    ldrh    r2, [r4]
    ldr     r0, [r7]
    ldrh    r2, [r4]
    ldr     r0, [r7]
    ldrh    r2, [r4]
    ldr     r0, [r7]
    ldrh    r2, [r4]
    TEND
    @ ---- p_ldr_io.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    ldr     r0, [r7]
    ldrh    r2, [r4]
    ldr     r0, [r7]
    ldrh    r2, [r4]
    ldr     r0, [r7]
    ldrh    r2, [r4]
    ldr     r0, [r7]
    ldrh    r2, [r4]
    ldr     r0, [r7]
    ldrh    r2, [r4]
    ldr     r0, [r7]
    ldrh    r2, [r4]
    ldr     r0, [r7]
    ldrh    r2, [r4]
    ldr     r0, [r7]
    ldrh    r2, [r4]
    ldr     r0, [r7]
    ldrh    r2, [r4]
    ldr     r0, [r7]
    ldrh    r2, [r4]
    ldr     r0, [r7]
    ldrh    r2, [r4]
    ldr     r0, [r7]
    ldrh    r2, [r4]
    ldr     r0, [r7]
    ldrh    r2, [r4]
    ldr     r0, [r7]
    ldrh    r2, [r4]
    ldr     r0, [r7]
    ldrh    r2, [r4]
    ldr     r0, [r7]
    ldrh    r2, [r4]
    ldr     r0, [r7]
    ldrh    r2, [r4]
    ldr     r0, [r7]
    ldrh    r2, [r4]
    ldr     r0, [r7]
    ldrh    r2, [r4]
    ldr     r0, [r7]
    ldrh    r2, [r4]
    ldr     r0, [r7]
    ldrh    r2, [r4]
    ldr     r0, [r7]
    ldrh    r2, [r4]
    ldr     r0, [r7]
    ldrh    r2, [r4]
    ldr     r0, [r7]
    ldrh    r2, [r4]
    ldr     r0, [r7]
    ldrh    r2, [r4]
    ldr     r0, [r7]
    ldrh    r2, [r4]
    ldr     r0, [r7]
    ldrh    r2, [r4]
    ldr     r0, [r7]
    ldrh    r2, [r4]
    ldr     r0, [r7]
    ldrh    r2, [r4]
    ldr     r0, [r7]
    ldrh    r2, [r4]
    ldr     r0, [r7]
    ldrh    r2, [r4]
    ldr     r0, [r7]
    ldrh    r2, [r4]
    ldr     r0, [r7]
    ldrh    r2, [r4]
    ldr     r0, [r7]
    ldrh    r2, [r4]
    ldr     r0, [r7]
    ldrh    r2, [r4]
    ldr     r0, [r7]
    ldrh    r2, [r4]
    ldr     r0, [r7]
    ldrh    r2, [r4]
    ldr     r0, [r7]
    ldrh    r2, [r4]
    ldr     r0, [r7]
    ldrh    r2, [r4]
    ldr     r0, [r7]
    ldrh    r2, [r4]
    TEND
    @ ---- p_io_io.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    TEND
    @ ---- p_io_io.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    ldrh    r2, [r4]
    TEND
    @ ---- p_ldr_vc.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    mov     r3, #0x04000000
    orr     r3, r3, #6
    SYNC    162
    TSTART
    ldr     r0, [r7]
    ldrh    r2, [r3]
    ldr     r0, [r7]
    ldrh    r2, [r3]
    ldr     r0, [r7]
    ldrh    r2, [r3]
    ldr     r0, [r7]
    ldrh    r2, [r3]
    ldr     r0, [r7]
    ldrh    r2, [r3]
    ldr     r0, [r7]
    ldrh    r2, [r3]
    ldr     r0, [r7]
    ldrh    r2, [r3]
    ldr     r0, [r7]
    ldrh    r2, [r3]
    TEND
    @ ---- p_ldr_vc.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    mov     r3, #0x04000000
    orr     r3, r3, #6
    SYNC    162
    TSTART
    ldr     r0, [r7]
    ldrh    r2, [r3]
    ldr     r0, [r7]
    ldrh    r2, [r3]
    ldr     r0, [r7]
    ldrh    r2, [r3]
    ldr     r0, [r7]
    ldrh    r2, [r3]
    ldr     r0, [r7]
    ldrh    r2, [r3]
    ldr     r0, [r7]
    ldrh    r2, [r3]
    ldr     r0, [r7]
    ldrh    r2, [r3]
    ldr     r0, [r7]
    ldrh    r2, [r3]
    ldr     r0, [r7]
    ldrh    r2, [r3]
    ldr     r0, [r7]
    ldrh    r2, [r3]
    ldr     r0, [r7]
    ldrh    r2, [r3]
    ldr     r0, [r7]
    ldrh    r2, [r3]
    ldr     r0, [r7]
    ldrh    r2, [r3]
    ldr     r0, [r7]
    ldrh    r2, [r3]
    ldr     r0, [r7]
    ldrh    r2, [r3]
    ldr     r0, [r7]
    ldrh    r2, [r3]
    ldr     r0, [r7]
    ldrh    r2, [r3]
    ldr     r0, [r7]
    ldrh    r2, [r3]
    ldr     r0, [r7]
    ldrh    r2, [r3]
    ldr     r0, [r7]
    ldrh    r2, [r3]
    ldr     r0, [r7]
    ldrh    r2, [r3]
    ldr     r0, [r7]
    ldrh    r2, [r3]
    ldr     r0, [r7]
    ldrh    r2, [r3]
    ldr     r0, [r7]
    ldrh    r2, [r3]
    ldr     r0, [r7]
    ldrh    r2, [r3]
    ldr     r0, [r7]
    ldrh    r2, [r3]
    ldr     r0, [r7]
    ldrh    r2, [r3]
    ldr     r0, [r7]
    ldrh    r2, [r3]
    ldr     r0, [r7]
    ldrh    r2, [r3]
    ldr     r0, [r7]
    ldrh    r2, [r3]
    ldr     r0, [r7]
    ldrh    r2, [r3]
    ldr     r0, [r7]
    ldrh    r2, [r3]
    ldr     r0, [r7]
    ldrh    r2, [r3]
    ldr     r0, [r7]
    ldrh    r2, [r3]
    ldr     r0, [r7]
    ldrh    r2, [r3]
    ldr     r0, [r7]
    ldrh    r2, [r3]
    ldr     r0, [r7]
    ldrh    r2, [r3]
    ldr     r0, [r7]
    ldrh    r2, [r3]
    ldr     r0, [r7]
    ldrh    r2, [r3]
    ldr     r0, [r7]
    ldrh    r2, [r3]
    TEND
    @ ---- p_nop_vc.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    mov     r3, #0x04000000
    orr     r3, r3, #6
    SYNC    162
    TSTART
    mov     r0, r0
    ldrh    r2, [r3]
    mov     r0, r0
    ldrh    r2, [r3]
    mov     r0, r0
    ldrh    r2, [r3]
    mov     r0, r0
    ldrh    r2, [r3]
    mov     r0, r0
    ldrh    r2, [r3]
    mov     r0, r0
    ldrh    r2, [r3]
    mov     r0, r0
    ldrh    r2, [r3]
    mov     r0, r0
    ldrh    r2, [r3]
    TEND
    @ ---- p_nop_vc.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    mov     r3, #0x04000000
    orr     r3, r3, #6
    SYNC    162
    TSTART
    mov     r0, r0
    ldrh    r2, [r3]
    mov     r0, r0
    ldrh    r2, [r3]
    mov     r0, r0
    ldrh    r2, [r3]
    mov     r0, r0
    ldrh    r2, [r3]
    mov     r0, r0
    ldrh    r2, [r3]
    mov     r0, r0
    ldrh    r2, [r3]
    mov     r0, r0
    ldrh    r2, [r3]
    mov     r0, r0
    ldrh    r2, [r3]
    mov     r0, r0
    ldrh    r2, [r3]
    mov     r0, r0
    ldrh    r2, [r3]
    mov     r0, r0
    ldrh    r2, [r3]
    mov     r0, r0
    ldrh    r2, [r3]
    mov     r0, r0
    ldrh    r2, [r3]
    mov     r0, r0
    ldrh    r2, [r3]
    mov     r0, r0
    ldrh    r2, [r3]
    mov     r0, r0
    ldrh    r2, [r3]
    mov     r0, r0
    ldrh    r2, [r3]
    mov     r0, r0
    ldrh    r2, [r3]
    mov     r0, r0
    ldrh    r2, [r3]
    mov     r0, r0
    ldrh    r2, [r3]
    mov     r0, r0
    ldrh    r2, [r3]
    mov     r0, r0
    ldrh    r2, [r3]
    mov     r0, r0
    ldrh    r2, [r3]
    mov     r0, r0
    ldrh    r2, [r3]
    mov     r0, r0
    ldrh    r2, [r3]
    mov     r0, r0
    ldrh    r2, [r3]
    mov     r0, r0
    ldrh    r2, [r3]
    mov     r0, r0
    ldrh    r2, [r3]
    mov     r0, r0
    ldrh    r2, [r3]
    mov     r0, r0
    ldrh    r2, [r3]
    mov     r0, r0
    ldrh    r2, [r3]
    mov     r0, r0
    ldrh    r2, [r3]
    mov     r0, r0
    ldrh    r2, [r3]
    mov     r0, r0
    ldrh    r2, [r3]
    mov     r0, r0
    ldrh    r2, [r3]
    mov     r0, r0
    ldrh    r2, [r3]
    mov     r0, r0
    ldrh    r2, [r3]
    mov     r0, r0
    ldrh    r2, [r3]
    mov     r0, r0
    ldrh    r2, [r3]
    mov     r0, r0
    ldrh    r2, [r3]
    TEND
    @ ---- p_str_io.8
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    str     r0, [r7]
    ldrh    r2, [r4]
    str     r0, [r7]
    ldrh    r2, [r4]
    str     r0, [r7]
    ldrh    r2, [r4]
    str     r0, [r7]
    ldrh    r2, [r4]
    str     r0, [r7]
    ldrh    r2, [r4]
    str     r0, [r7]
    ldrh    r2, [r4]
    str     r0, [r7]
    ldrh    r2, [r4]
    str     r0, [r7]
    ldrh    r2, [r4]
    TEND
    @ ---- p_str_io.40
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    SYNC    162
    TSTART
    str     r0, [r7]
    ldrh    r2, [r4]
    str     r0, [r7]
    ldrh    r2, [r4]
    str     r0, [r7]
    ldrh    r2, [r4]
    str     r0, [r7]
    ldrh    r2, [r4]
    str     r0, [r7]
    ldrh    r2, [r4]
    str     r0, [r7]
    ldrh    r2, [r4]
    str     r0, [r7]
    ldrh    r2, [r4]
    str     r0, [r7]
    ldrh    r2, [r4]
    str     r0, [r7]
    ldrh    r2, [r4]
    str     r0, [r7]
    ldrh    r2, [r4]
    str     r0, [r7]
    ldrh    r2, [r4]
    str     r0, [r7]
    ldrh    r2, [r4]
    str     r0, [r7]
    ldrh    r2, [r4]
    str     r0, [r7]
    ldrh    r2, [r4]
    str     r0, [r7]
    ldrh    r2, [r4]
    str     r0, [r7]
    ldrh    r2, [r4]
    str     r0, [r7]
    ldrh    r2, [r4]
    str     r0, [r7]
    ldrh    r2, [r4]
    str     r0, [r7]
    ldrh    r2, [r4]
    str     r0, [r7]
    ldrh    r2, [r4]
    str     r0, [r7]
    ldrh    r2, [r4]
    str     r0, [r7]
    ldrh    r2, [r4]
    str     r0, [r7]
    ldrh    r2, [r4]
    str     r0, [r7]
    ldrh    r2, [r4]
    str     r0, [r7]
    ldrh    r2, [r4]
    str     r0, [r7]
    ldrh    r2, [r4]
    str     r0, [r7]
    ldrh    r2, [r4]
    str     r0, [r7]
    ldrh    r2, [r4]
    str     r0, [r7]
    ldrh    r2, [r4]
    str     r0, [r7]
    ldrh    r2, [r4]
    str     r0, [r7]
    ldrh    r2, [r4]
    str     r0, [r7]
    ldrh    r2, [r4]
    str     r0, [r7]
    ldrh    r2, [r4]
    str     r0, [r7]
    ldrh    r2, [r4]
    str     r0, [r7]
    ldrh    r2, [r4]
    str     r0, [r7]
    ldrh    r2, [r4]
    str     r0, [r7]
    ldrh    r2, [r4]
    str     r0, [r7]
    ldrh    r2, [r4]
    str     r0, [r7]
    ldrh    r2, [r4]
    str     r0, [r7]
    ldrh    r2, [r4]
    TEND
    @ ---- d32_ew_iw.32
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    mov     r0, #0x04000000
    orr     r0, r0, #0xD4
    mov     r2, #0x80000000
    orr     r2, r2, #67108864
    orr     r2, r2, #32
    SYNC    162
    TSTART
    str     r6, [r0]
    str     r7, [r0, #4]
    str     r2, [r0, #8]
    mov     r0, r0
    mov     r0, r0
    TEND
    @ ---- d32_ew_iw.160
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    mov     r0, #0x04000000
    orr     r0, r0, #0xD4
    mov     r2, #0x80000000
    orr     r2, r2, #67108864
    orr     r2, r2, #160
    SYNC    162
    TSTART
    str     r6, [r0]
    str     r7, [r0, #4]
    str     r2, [r0, #8]
    mov     r0, r0
    mov     r0, r0
    TEND
    @ ---- d16_ew_iw.32
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    mov     r0, #0x04000000
    orr     r0, r0, #0xD4
    mov     r2, #0x80000000
    orr     r2, r2, #32
    SYNC    162
    TSTART
    str     r6, [r0]
    str     r7, [r0, #4]
    str     r2, [r0, #8]
    mov     r0, r0
    mov     r0, r0
    TEND
    @ ---- d16_ew_iw.160
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    mov     r0, #0x04000000
    orr     r0, r0, #0xD4
    mov     r2, #0x80000000
    orr     r2, r2, #160
    SYNC    162
    TSTART
    str     r6, [r0]
    str     r7, [r0, #4]
    str     r2, [r0, #8]
    mov     r0, r0
    mov     r0, r0
    TEND
    @ ---- d32_rom_iw.32
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    mov     r0, #0x04000000
    orr     r0, r0, #0xD4
    mov     r2, #0x80000000
    orr     r2, r2, #67108864
    orr     r2, r2, #32
    SYNC    162
    TSTART
    str     r9, [r0]
    str     r7, [r0, #4]
    str     r2, [r0, #8]
    mov     r0, r0
    mov     r0, r0
    TEND
    @ ---- d32_rom_iw.160
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    mov     r0, #0x04000000
    orr     r0, r0, #0xD4
    mov     r2, #0x80000000
    orr     r2, r2, #67108864
    orr     r2, r2, #160
    SYNC    162
    TSTART
    str     r9, [r0]
    str     r7, [r0, #4]
    str     r2, [r0, #8]
    mov     r0, r0
    mov     r0, r0
    TEND
    @ ---- d32_iw_ew.32
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    mov     r0, #0x04000000
    orr     r0, r0, #0xD4
    mov     r2, #0x80000000
    orr     r2, r2, #67108864
    orr     r2, r2, #32
    SYNC    162
    TSTART
    str     r7, [r0]
    str     r6, [r0, #4]
    str     r2, [r0, #8]
    mov     r0, r0
    mov     r0, r0
    TEND
    @ ---- d32_iw_ew.160
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    mov     r0, #0x04000000
    orr     r0, r0, #0xD4
    mov     r2, #0x80000000
    orr     r2, r2, #67108864
    orr     r2, r2, #160
    SYNC    162
    TSTART
    str     r7, [r0]
    str     r6, [r0, #4]
    str     r2, [r0, #8]
    mov     r0, r0
    mov     r0, r0
    TEND
    @ ---- d16_ew_vr.32
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    mov     r0, #0x04000000
    orr     r0, r0, #0xD4
    mov     r2, #0x80000000
    orr     r2, r2, #32
    SYNC    162
    TSTART
    str     r6, [r0]
    str     r10, [r0, #4]
    str     r2, [r0, #8]
    mov     r0, r0
    mov     r0, r0
    TEND
    @ ---- d16_ew_vr.160
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    mov     r0, #0x04000000
    orr     r0, r0, #0xD4
    mov     r2, #0x80000000
    orr     r2, r2, #160
    SYNC    162
    TSTART
    str     r6, [r0]
    str     r10, [r0, #4]
    str     r2, [r0, #8]
    mov     r0, r0
    mov     r0, r0
    TEND
    @ ---- d16_ew_vr_vis.32
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    mov     r0, #0x04000000
    orr     r0, r0, #0xD4
    mov     r2, #0x80000000
    orr     r2, r2, #32
    SYNC    60
    TSTART
    str     r6, [r0]
    str     r10, [r0, #4]
    str     r2, [r0, #8]
    mov     r0, r0
    mov     r0, r0
    TEND
    @ ---- d16_ew_vr_vis.160
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    mov     r0, #0x04000000
    orr     r0, r0, #0xD4
    mov     r2, #0x80000000
    orr     r2, r2, #160
    SYNC    60
    TSTART
    str     r6, [r0]
    str     r10, [r0, #4]
    str     r2, [r0, #8]
    mov     r0, r0
    mov     r0, r0
    TEND
    @ ---- d32_ew_vr_vis.32
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    mov     r0, #0x04000000
    orr     r0, r0, #0xD4
    mov     r2, #0x80000000
    orr     r2, r2, #67108864
    orr     r2, r2, #32
    SYNC    60
    TSTART
    str     r6, [r0]
    str     r10, [r0, #4]
    str     r2, [r0, #8]
    mov     r0, r0
    mov     r0, r0
    TEND
    @ ---- d32_ew_vr_vis.160
    mov     r7, #0x03000000
    orr     r7, r7, #0x1000
    mov     r6, #0x02000000
    orr     r6, r6, #0x4000
    mov     r9, #0x08000000
    orr     r9, r9, #0x8000
    mov     r10, #0x06000000
    mov     r0, #0x04000000
    orr     r0, r0, #0xD4
    mov     r2, #0x80000000
    orr     r2, r2, #67108864
    orr     r2, r2, #160
    SYNC    60
    TSTART
    str     r6, [r0]
    str     r10, [r0, #4]
    str     r2, [r0, #8]
    mov     r0, r0
    mov     r0, r0
    TEND
    b       9995f
9995:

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
    mov     r0, r8, lsr #1         @ two measurements to a row
    mul     r3, r2, r0
    tst     r8, #1
    addne   r3, r3, #32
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
