
.arm
.section .text
.global _start
_start:
    b       main
    .space  0xBC
main:
    mov     sp, #0x03000000
    orr     sp, sp, #0x7F00
    @ copy the test routine into IWRAM
    ldr     r0, =test_start
    ldr     r1, =test_end
    mov     r2, #0x03000000
1:  ldr     r3, [r0], #4
    str     r3, [r2], #4
    cmp     r0, r1
    blo     1b
    mov     r0, #0x03000000
    bx      r0
    .pool

test_start:
    mov     r12, #0x04000000
    mov     r1, #3
    orr     r1, r1, #1024
    strh    r1, [r12]
    mov     r4, #0x04000000
    orr     r4, r4, #0x100        @ timer 0
    mov     r10, #0x07000000
    mov     r11, #0x02000000
    orr     r11, r11, #0x8000     @ results

    @ ---- measurement 0
    mov     r5, #0x04000000
    orr     r5, r5, #6
20: ldrh    r1, [r5]
    cmp     r1, #60
    bne     20b
30: ldrh    r1, [r12, #4]
    tst     r1, #2                @ wait for H-Blank to clear
    bne     30b

    mov     r1, #0
    strh    r1, [r4, #2]
    strh    r1, [r4]
    mov     r1, #0x80
    strh    r1, [r4, #2]
        str     r0, [r10]
    ldrh    r5, [r4]
    mov     r1, #0
    strh    r1, [r4, #2]
    str     r5, [r11], #4
    @ let the beam leave this line so the next measurement re-syncs
    mov     r5, #0x04000000
    orr     r5, r5, #6

    @ ---- measurement 1
    mov     r5, #0x04000000
    orr     r5, r5, #6
21: ldrh    r1, [r5]
    cmp     r1, #61
    bne     21b
31: ldrh    r1, [r12, #4]
    tst     r1, #2                @ wait for H-Blank to clear
    bne     31b
    mov     r0, r0
    mov     r1, #0
    strh    r1, [r4, #2]
    strh    r1, [r4]
    mov     r1, #0x80
    strh    r1, [r4, #2]
        str     r0, [r10]
    ldrh    r5, [r4]
    mov     r1, #0
    strh    r1, [r4, #2]
    str     r5, [r11], #4
    @ let the beam leave this line so the next measurement re-syncs
    mov     r5, #0x04000000
    orr     r5, r5, #6

    @ ---- measurement 2
    mov     r5, #0x04000000
    orr     r5, r5, #6
22: ldrh    r1, [r5]
    cmp     r1, #62
    bne     22b
32: ldrh    r1, [r12, #4]
    tst     r1, #2                @ wait for H-Blank to clear
    bne     32b
    mov     r0, r0
    mov     r0, r0
    mov     r1, #0
    strh    r1, [r4, #2]
    strh    r1, [r4]
    mov     r1, #0x80
    strh    r1, [r4, #2]
        str     r0, [r10]
    ldrh    r5, [r4]
    mov     r1, #0
    strh    r1, [r4, #2]
    str     r5, [r11], #4
    @ let the beam leave this line so the next measurement re-syncs
    mov     r5, #0x04000000
    orr     r5, r5, #6

    @ ---- measurement 3
    mov     r5, #0x04000000
    orr     r5, r5, #6
23: ldrh    r1, [r5]
    cmp     r1, #63
    bne     23b
33: ldrh    r1, [r12, #4]
    tst     r1, #2                @ wait for H-Blank to clear
    bne     33b
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r1, #0
    strh    r1, [r4, #2]
    strh    r1, [r4]
    mov     r1, #0x80
    strh    r1, [r4, #2]
        str     r0, [r10]
    ldrh    r5, [r4]
    mov     r1, #0
    strh    r1, [r4, #2]
    str     r5, [r11], #4
    @ let the beam leave this line so the next measurement re-syncs
    mov     r5, #0x04000000
    orr     r5, r5, #6

    @ ---- measurement 4
    mov     r5, #0x04000000
    orr     r5, r5, #6
24: ldrh    r1, [r5]
    cmp     r1, #64
    bne     24b
34: ldrh    r1, [r12, #4]
    tst     r1, #2                @ wait for H-Blank to clear
    bne     34b
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r1, #0
    strh    r1, [r4, #2]
    strh    r1, [r4]
    mov     r1, #0x80
    strh    r1, [r4, #2]
        str     r0, [r10]
    ldrh    r5, [r4]
    mov     r1, #0
    strh    r1, [r4, #2]
    str     r5, [r11], #4
    @ let the beam leave this line so the next measurement re-syncs
    mov     r5, #0x04000000
    orr     r5, r5, #6

    @ ---- measurement 5
    mov     r5, #0x04000000
    orr     r5, r5, #6
25: ldrh    r1, [r5]
    cmp     r1, #65
    bne     25b
35: ldrh    r1, [r12, #4]
    tst     r1, #2                @ wait for H-Blank to clear
    bne     35b
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r1, #0
    strh    r1, [r4, #2]
    strh    r1, [r4]
    mov     r1, #0x80
    strh    r1, [r4, #2]
        str     r0, [r10]
    ldrh    r5, [r4]
    mov     r1, #0
    strh    r1, [r4, #2]
    str     r5, [r11], #4
    @ let the beam leave this line so the next measurement re-syncs
    mov     r5, #0x04000000
    orr     r5, r5, #6

    @ ---- measurement 6
    mov     r5, #0x04000000
    orr     r5, r5, #6
26: ldrh    r1, [r5]
    cmp     r1, #66
    bne     26b
36: ldrh    r1, [r12, #4]
    tst     r1, #2                @ wait for H-Blank to clear
    bne     36b
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r1, #0
    strh    r1, [r4, #2]
    strh    r1, [r4]
    mov     r1, #0x80
    strh    r1, [r4, #2]
        str     r0, [r10]
    ldrh    r5, [r4]
    mov     r1, #0
    strh    r1, [r4, #2]
    str     r5, [r11], #4
    @ let the beam leave this line so the next measurement re-syncs
    mov     r5, #0x04000000
    orr     r5, r5, #6

    @ ---- measurement 7
    mov     r5, #0x04000000
    orr     r5, r5, #6
27: ldrh    r1, [r5]
    cmp     r1, #67
    bne     27b
37: ldrh    r1, [r12, #4]
    tst     r1, #2                @ wait for H-Blank to clear
    bne     37b
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r1, #0
    strh    r1, [r4, #2]
    strh    r1, [r4]
    mov     r1, #0x80
    strh    r1, [r4, #2]
        str     r0, [r10]
    ldrh    r5, [r4]
    mov     r1, #0
    strh    r1, [r4, #2]
    str     r5, [r11], #4
    @ let the beam leave this line so the next measurement re-syncs
    mov     r5, #0x04000000
    orr     r5, r5, #6

    @ ---- measurement 8
    mov     r5, #0x04000000
    orr     r5, r5, #6
28: ldrh    r1, [r5]
    cmp     r1, #68
    bne     28b
38: ldrh    r1, [r12, #4]
    tst     r1, #2                @ wait for H-Blank to clear
    bne     38b
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r1, #0
    strh    r1, [r4, #2]
    strh    r1, [r4]
    mov     r1, #0x80
    strh    r1, [r4, #2]
        str     r0, [r10]
    ldrh    r5, [r4]
    mov     r1, #0
    strh    r1, [r4, #2]
    str     r5, [r11], #4
    @ let the beam leave this line so the next measurement re-syncs
    mov     r5, #0x04000000
    orr     r5, r5, #6

    @ ---- measurement 9
    mov     r5, #0x04000000
    orr     r5, r5, #6
29: ldrh    r1, [r5]
    cmp     r1, #69
    bne     29b
39: ldrh    r1, [r12, #4]
    tst     r1, #2                @ wait for H-Blank to clear
    bne     39b
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r0, r0
    mov     r1, #0
    strh    r1, [r4, #2]
    strh    r1, [r4]
    mov     r1, #0x80
    strh    r1, [r4, #2]
        str     r0, [r10]
    ldrh    r5, [r4]
    mov     r1, #0
    strh    r1, [r4, #2]
    str     r5, [r11], #4
    @ let the beam leave this line so the next measurement re-syncs
    mov     r5, #0x04000000
    orr     r5, r5, #6

    @ ---- measurement 10
    mov     r5, #0x04000000
    orr     r5, r5, #6
210: ldrh    r1, [r5]
    cmp     r1, #70
    bne     210b
310: ldrh    r1, [r12, #4]
    tst     r1, #2                @ wait for H-Blank to clear
    bne     310b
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
    mov     r1, #0
    strh    r1, [r4, #2]
    strh    r1, [r4]
    mov     r1, #0x80
    strh    r1, [r4, #2]
        str     r0, [r10]
    ldrh    r5, [r4]
    mov     r1, #0
    strh    r1, [r4, #2]
    str     r5, [r11], #4
    @ let the beam leave this line so the next measurement re-syncs
    mov     r5, #0x04000000
    orr     r5, r5, #6

    @ ---- measurement 11
    mov     r5, #0x04000000
    orr     r5, r5, #6
211: ldrh    r1, [r5]
    cmp     r1, #71
    bne     211b
311: ldrh    r1, [r12, #4]
    tst     r1, #2                @ wait for H-Blank to clear
    bne     311b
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
    mov     r1, #0
    strh    r1, [r4, #2]
    strh    r1, [r4]
    mov     r1, #0x80
    strh    r1, [r4, #2]
        str     r0, [r10]
    ldrh    r5, [r4]
    mov     r1, #0
    strh    r1, [r4, #2]
    str     r5, [r11], #4
    @ let the beam leave this line so the next measurement re-syncs
    mov     r5, #0x04000000
    orr     r5, r5, #6

    @ ---- measurement 12
    mov     r5, #0x04000000
    orr     r5, r5, #6
212: ldrh    r1, [r5]
    cmp     r1, #72
    bne     212b
312: ldrh    r1, [r12, #4]
    tst     r1, #2                @ wait for H-Blank to clear
    bne     312b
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
    mov     r1, #0
    strh    r1, [r4, #2]
    strh    r1, [r4]
    mov     r1, #0x80
    strh    r1, [r4, #2]
        str     r0, [r10]
    ldrh    r5, [r4]
    mov     r1, #0
    strh    r1, [r4, #2]
    str     r5, [r11], #4
    @ let the beam leave this line so the next measurement re-syncs
    mov     r5, #0x04000000
    orr     r5, r5, #6

    @ ---- measurement 13
    mov     r5, #0x04000000
    orr     r5, r5, #6
213: ldrh    r1, [r5]
    cmp     r1, #73
    bne     213b
313: ldrh    r1, [r12, #4]
    tst     r1, #2                @ wait for H-Blank to clear
    bne     313b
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
    mov     r1, #0
    strh    r1, [r4, #2]
    strh    r1, [r4]
    mov     r1, #0x80
    strh    r1, [r4, #2]
        str     r0, [r10]
    ldrh    r5, [r4]
    mov     r1, #0
    strh    r1, [r4, #2]
    str     r5, [r11], #4
    @ let the beam leave this line so the next measurement re-syncs
    mov     r5, #0x04000000
    orr     r5, r5, #6

    @ ---- measurement 14
    mov     r5, #0x04000000
    orr     r5, r5, #6
214: ldrh    r1, [r5]
    cmp     r1, #74
    bne     214b
314: ldrh    r1, [r12, #4]
    tst     r1, #2                @ wait for H-Blank to clear
    bne     314b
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
    mov     r1, #0
    strh    r1, [r4, #2]
    strh    r1, [r4]
    mov     r1, #0x80
    strh    r1, [r4, #2]
        str     r0, [r10]
    ldrh    r5, [r4]
    mov     r1, #0
    strh    r1, [r4, #2]
    str     r5, [r11], #4
    @ let the beam leave this line so the next measurement re-syncs
    mov     r5, #0x04000000
    orr     r5, r5, #6

    @ ---- measurement 15
    mov     r5, #0x04000000
    orr     r5, r5, #6
215: ldrh    r1, [r5]
    cmp     r1, #75
    bne     215b
315: ldrh    r1, [r12, #4]
    tst     r1, #2                @ wait for H-Blank to clear
    bne     315b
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
    mov     r1, #0
    strh    r1, [r4, #2]
    strh    r1, [r4]
    mov     r1, #0x80
    strh    r1, [r4, #2]
        str     r0, [r10]
    ldrh    r5, [r4]
    mov     r1, #0
    strh    r1, [r4, #2]
    str     r5, [r11], #4
    @ let the beam leave this line so the next measurement re-syncs
    mov     r5, #0x04000000
    orr     r5, r5, #6

    @ ---- measurement 16
    mov     r5, #0x04000000
    orr     r5, r5, #6
216: ldrh    r1, [r5]
    cmp     r1, #76
    bne     216b
316: ldrh    r1, [r12, #4]
    tst     r1, #2                @ wait for H-Blank to clear
    bne     316b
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
    mov     r1, #0
    strh    r1, [r4, #2]
    strh    r1, [r4]
    mov     r1, #0x80
    strh    r1, [r4, #2]
        str     r0, [r10]
    ldrh    r5, [r4]
    mov     r1, #0
    strh    r1, [r4, #2]
    str     r5, [r11], #4
    @ let the beam leave this line so the next measurement re-syncs
    mov     r5, #0x04000000
    orr     r5, r5, #6

    @ ---- measurement 17
    mov     r5, #0x04000000
    orr     r5, r5, #6
217: ldrh    r1, [r5]
    cmp     r1, #77
    bne     217b
317: ldrh    r1, [r12, #4]
    tst     r1, #2                @ wait for H-Blank to clear
    bne     317b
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
    mov     r1, #0
    strh    r1, [r4, #2]
    strh    r1, [r4]
    mov     r1, #0x80
    strh    r1, [r4, #2]
        str     r0, [r10]
    ldrh    r5, [r4]
    mov     r1, #0
    strh    r1, [r4, #2]
    str     r5, [r11], #4
    @ let the beam leave this line so the next measurement re-syncs
    mov     r5, #0x04000000
    orr     r5, r5, #6

    @ ---- measurement 18
    mov     r5, #0x04000000
    orr     r5, r5, #6
218: ldrh    r1, [r5]
    cmp     r1, #78
    bne     218b
318: ldrh    r1, [r12, #4]
    tst     r1, #2                @ wait for H-Blank to clear
    bne     318b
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
    mov     r1, #0
    strh    r1, [r4, #2]
    strh    r1, [r4]
    mov     r1, #0x80
    strh    r1, [r4, #2]
        str     r0, [r10]
    ldrh    r5, [r4]
    mov     r1, #0
    strh    r1, [r4, #2]
    str     r5, [r11], #4
    @ let the beam leave this line so the next measurement re-syncs
    mov     r5, #0x04000000
    orr     r5, r5, #6

    @ ---- measurement 19
    mov     r5, #0x04000000
    orr     r5, r5, #6
219: ldrh    r1, [r5]
    cmp     r1, #79
    bne     219b
319: ldrh    r1, [r12, #4]
    tst     r1, #2                @ wait for H-Blank to clear
    bne     319b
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
    mov     r1, #0
    strh    r1, [r4, #2]
    strh    r1, [r4]
    mov     r1, #0x80
    strh    r1, [r4, #2]
        str     r0, [r10]
    ldrh    r5, [r4]
    mov     r1, #0
    strh    r1, [r4, #2]
    str     r5, [r11], #4
    @ let the beam leave this line so the next measurement re-syncs
    mov     r5, #0x04000000
    orr     r5, r5, #6

    @ ---- measurement 20
    mov     r5, #0x04000000
    orr     r5, r5, #6
220: ldrh    r1, [r5]
    cmp     r1, #80
    bne     220b
320: ldrh    r1, [r12, #4]
    tst     r1, #2                @ wait for H-Blank to clear
    bne     320b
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
    mov     r1, #0
    strh    r1, [r4, #2]
    strh    r1, [r4]
    mov     r1, #0x80
    strh    r1, [r4, #2]
        str     r0, [r10]
    ldrh    r5, [r4]
    mov     r1, #0
    strh    r1, [r4, #2]
    str     r5, [r11], #4
    @ let the beam leave this line so the next measurement re-syncs
    mov     r5, #0x04000000
    orr     r5, r5, #6

    @ ---- measurement 21
    mov     r5, #0x04000000
    orr     r5, r5, #6
221: ldrh    r1, [r5]
    cmp     r1, #81
    bne     221b
321: ldrh    r1, [r12, #4]
    tst     r1, #2                @ wait for H-Blank to clear
    bne     321b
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
    mov     r1, #0
    strh    r1, [r4, #2]
    strh    r1, [r4]
    mov     r1, #0x80
    strh    r1, [r4, #2]
        str     r0, [r10]
    ldrh    r5, [r4]
    mov     r1, #0
    strh    r1, [r4, #2]
    str     r5, [r11], #4
    @ let the beam leave this line so the next measurement re-syncs
    mov     r5, #0x04000000
    orr     r5, r5, #6

    @ ---- measurement 22
    mov     r5, #0x04000000
    orr     r5, r5, #6
222: ldrh    r1, [r5]
    cmp     r1, #82
    bne     222b
322: ldrh    r1, [r12, #4]
    tst     r1, #2                @ wait for H-Blank to clear
    bne     322b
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
    mov     r1, #0
    strh    r1, [r4, #2]
    strh    r1, [r4]
    mov     r1, #0x80
    strh    r1, [r4, #2]
        str     r0, [r10]
    ldrh    r5, [r4]
    mov     r1, #0
    strh    r1, [r4, #2]
    str     r5, [r11], #4
    @ let the beam leave this line so the next measurement re-syncs
    mov     r5, #0x04000000
    orr     r5, r5, #6

    @ ---- measurement 23
    mov     r5, #0x04000000
    orr     r5, r5, #6
223: ldrh    r1, [r5]
    cmp     r1, #83
    bne     223b
323: ldrh    r1, [r12, #4]
    tst     r1, #2                @ wait for H-Blank to clear
    bne     323b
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
    mov     r1, #0
    strh    r1, [r4, #2]
    strh    r1, [r4]
    mov     r1, #0x80
    strh    r1, [r4, #2]
        str     r0, [r10]
    ldrh    r5, [r4]
    mov     r1, #0
    strh    r1, [r4, #2]
    str     r5, [r11], #4
    @ let the beam leave this line so the next measurement re-syncs
    mov     r5, #0x04000000
    orr     r5, r5, #6

    @ ---- measurement 24
    mov     r5, #0x04000000
    orr     r5, r5, #6
224: ldrh    r1, [r5]
    cmp     r1, #84
    bne     224b
324: ldrh    r1, [r12, #4]
    tst     r1, #2                @ wait for H-Blank to clear
    bne     324b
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
    mov     r1, #0
    strh    r1, [r4, #2]
    strh    r1, [r4]
    mov     r1, #0x80
    strh    r1, [r4, #2]
        str     r0, [r10]
    ldrh    r5, [r4]
    mov     r1, #0
    strh    r1, [r4, #2]
    str     r5, [r11], #4
    @ let the beam leave this line so the next measurement re-syncs
    mov     r5, #0x04000000
    orr     r5, r5, #6

    @ ---- measurement 25
    mov     r5, #0x04000000
    orr     r5, r5, #6
225: ldrh    r1, [r5]
    cmp     r1, #85
    bne     225b
325: ldrh    r1, [r12, #4]
    tst     r1, #2                @ wait for H-Blank to clear
    bne     325b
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
    mov     r1, #0
    strh    r1, [r4, #2]
    strh    r1, [r4]
    mov     r1, #0x80
    strh    r1, [r4, #2]
        str     r0, [r10]
    ldrh    r5, [r4]
    mov     r1, #0
    strh    r1, [r4, #2]
    str     r5, [r11], #4
    @ let the beam leave this line so the next measurement re-syncs
    mov     r5, #0x04000000
    orr     r5, r5, #6

    @ ---- measurement 26
    mov     r5, #0x04000000
    orr     r5, r5, #6
226: ldrh    r1, [r5]
    cmp     r1, #86
    bne     226b
326: ldrh    r1, [r12, #4]
    tst     r1, #2                @ wait for H-Blank to clear
    bne     326b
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
    mov     r1, #0
    strh    r1, [r4, #2]
    strh    r1, [r4]
    mov     r1, #0x80
    strh    r1, [r4, #2]
        str     r0, [r10]
    ldrh    r5, [r4]
    mov     r1, #0
    strh    r1, [r4, #2]
    str     r5, [r11], #4
    @ let the beam leave this line so the next measurement re-syncs
    mov     r5, #0x04000000
    orr     r5, r5, #6

    @ ---- measurement 27
    mov     r5, #0x04000000
    orr     r5, r5, #6
227: ldrh    r1, [r5]
    cmp     r1, #87
    bne     227b
327: ldrh    r1, [r12, #4]
    tst     r1, #2                @ wait for H-Blank to clear
    bne     327b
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
    mov     r1, #0
    strh    r1, [r4, #2]
    strh    r1, [r4]
    mov     r1, #0x80
    strh    r1, [r4, #2]
        str     r0, [r10]
    ldrh    r5, [r4]
    mov     r1, #0
    strh    r1, [r4, #2]
    str     r5, [r11], #4
    @ let the beam leave this line so the next measurement re-syncs
    mov     r5, #0x04000000
    orr     r5, r5, #6

    @ ---- measurement 28
    mov     r5, #0x04000000
    orr     r5, r5, #6
228: ldrh    r1, [r5]
    cmp     r1, #88
    bne     228b
328: ldrh    r1, [r12, #4]
    tst     r1, #2                @ wait for H-Blank to clear
    bne     328b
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
    mov     r1, #0
    strh    r1, [r4, #2]
    strh    r1, [r4]
    mov     r1, #0x80
    strh    r1, [r4, #2]
        str     r0, [r10]
    ldrh    r5, [r4]
    mov     r1, #0
    strh    r1, [r4, #2]
    str     r5, [r11], #4
    @ let the beam leave this line so the next measurement re-syncs
    mov     r5, #0x04000000
    orr     r5, r5, #6

    @ ---- measurement 29
    mov     r5, #0x04000000
    orr     r5, r5, #6
229: ldrh    r1, [r5]
    cmp     r1, #89
    bne     229b
329: ldrh    r1, [r12, #4]
    tst     r1, #2                @ wait for H-Blank to clear
    bne     329b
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
    mov     r1, #0
    strh    r1, [r4, #2]
    strh    r1, [r4]
    mov     r1, #0x80
    strh    r1, [r4, #2]
        str     r0, [r10]
    ldrh    r5, [r4]
    mov     r1, #0
    strh    r1, [r4, #2]
    str     r5, [r11], #4
    @ let the beam leave this line so the next measurement re-syncs
    mov     r5, #0x04000000
    orr     r5, r5, #6

    @ ---- measurement 30
    mov     r5, #0x04000000
    orr     r5, r5, #6
230: ldrh    r1, [r5]
    cmp     r1, #90
    bne     230b
330: ldrh    r1, [r12, #4]
    tst     r1, #2                @ wait for H-Blank to clear
    bne     330b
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
    mov     r1, #0
    strh    r1, [r4, #2]
    strh    r1, [r4]
    mov     r1, #0x80
    strh    r1, [r4, #2]
        str     r0, [r10]
    ldrh    r5, [r4]
    mov     r1, #0
    strh    r1, [r4, #2]
    str     r5, [r11], #4
    @ let the beam leave this line so the next measurement re-syncs
    mov     r5, #0x04000000
    orr     r5, r5, #6

    @ ---- measurement 31
    mov     r5, #0x04000000
    orr     r5, r5, #6
231: ldrh    r1, [r5]
    cmp     r1, #91
    bne     231b
331: ldrh    r1, [r12, #4]
    tst     r1, #2                @ wait for H-Blank to clear
    bne     331b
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
    mov     r1, #0
    strh    r1, [r4, #2]
    strh    r1, [r4]
    mov     r1, #0x80
    strh    r1, [r4, #2]
        str     r0, [r10]
    ldrh    r5, [r4]
    mov     r1, #0
    strh    r1, [r4, #2]
    str     r5, [r11], #4
    @ let the beam leave this line so the next measurement re-syncs
    mov     r5, #0x04000000
    orr     r5, r5, #6

    @ render: 32 rows of 32 bits, white = 1
    mov     r1, #0x0400
    orr     r1, r1, #3
    strh    r1, [r12]
    mov     r11, #0x02000000
    orr     r11, r11, #0x8000
    mov     r9, #0x06000000
    mov     r8, #0
rloop:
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
    cmp     r8, #32
    blt     rloop
9:  b       9b
test_end:
