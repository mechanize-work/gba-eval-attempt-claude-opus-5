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
.macro RECF
    mrs     r9, cpsr
    and     r9, r9, #0xF0000000
    REC     r9
.endm

    mov     r0, #0
    mov     r1, #0
    muls    r2, r0, r1
    RECF
    mov     r0, #0
    mov     r1, #1
    muls    r2, r0, r1
    RECF
    mov     r0, #0
    mov     r1, #255
    orr     r1, r1, #65280
    orr     r1, r1, #16711680
    orr     r1, r1, #2130706432
    muls    r2, r0, r1
    RECF
    mov     r0, #0
    mov     r1, #0
    orr     r1, r1, #2147483648
    muls    r2, r0, r1
    RECF
    mov     r0, #0
    mov     r1, #255
    orr     r1, r1, #65280
    orr     r1, r1, #16711680
    orr     r1, r1, #4278190080
    muls    r2, r0, r1
    RECF
    mov     r0, #0
    mov     r1, #255
    orr     r1, r1, #65280
    muls    r2, r0, r1
    RECF
    mov     r0, #0
    mov     r1, #0
    orr     r1, r1, #16711680
    orr     r1, r1, #4278190080
    muls    r2, r0, r1
    RECF
    mov     r0, #0
    mov     r1, #120
    orr     r1, r1, #22016
    orr     r1, r1, #3407872
    orr     r1, r1, #301989888
    muls    r2, r0, r1
    RECF
    mov     r0, #1
    mov     r1, #0
    muls    r2, r0, r1
    RECF
    mov     r0, #1
    mov     r1, #1
    muls    r2, r0, r1
    RECF
    mov     r0, #1
    mov     r1, #255
    orr     r1, r1, #65280
    orr     r1, r1, #16711680
    orr     r1, r1, #2130706432
    muls    r2, r0, r1
    RECF
    mov     r0, #1
    mov     r1, #0
    orr     r1, r1, #2147483648
    muls    r2, r0, r1
    RECF
    mov     r0, #1
    mov     r1, #255
    orr     r1, r1, #65280
    orr     r1, r1, #16711680
    orr     r1, r1, #4278190080
    muls    r2, r0, r1
    RECF
    mov     r0, #1
    mov     r1, #255
    orr     r1, r1, #65280
    muls    r2, r0, r1
    RECF
    mov     r0, #1
    mov     r1, #0
    orr     r1, r1, #16711680
    orr     r1, r1, #4278190080
    muls    r2, r0, r1
    RECF
    mov     r0, #1
    mov     r1, #120
    orr     r1, r1, #22016
    orr     r1, r1, #3407872
    orr     r1, r1, #301989888
    muls    r2, r0, r1
    RECF
    mov     r0, #255
    orr     r0, r0, #65280
    orr     r0, r0, #16711680
    orr     r0, r0, #2130706432
    mov     r1, #0
    muls    r2, r0, r1
    RECF
    mov     r0, #255
    orr     r0, r0, #65280
    orr     r0, r0, #16711680
    orr     r0, r0, #2130706432
    mov     r1, #1
    muls    r2, r0, r1
    RECF
    mov     r0, #255
    orr     r0, r0, #65280
    orr     r0, r0, #16711680
    orr     r0, r0, #2130706432
    mov     r1, #255
    orr     r1, r1, #65280
    orr     r1, r1, #16711680
    orr     r1, r1, #2130706432
    muls    r2, r0, r1
    RECF
    mov     r0, #255
    orr     r0, r0, #65280
    orr     r0, r0, #16711680
    orr     r0, r0, #2130706432
    mov     r1, #0
    orr     r1, r1, #2147483648
    muls    r2, r0, r1
    RECF
    mov     r0, #255
    orr     r0, r0, #65280
    orr     r0, r0, #16711680
    orr     r0, r0, #2130706432
    mov     r1, #255
    orr     r1, r1, #65280
    orr     r1, r1, #16711680
    orr     r1, r1, #4278190080
    muls    r2, r0, r1
    RECF
    mov     r0, #255
    orr     r0, r0, #65280
    orr     r0, r0, #16711680
    orr     r0, r0, #2130706432
    mov     r1, #255
    orr     r1, r1, #65280
    muls    r2, r0, r1
    RECF
    mov     r0, #255
    orr     r0, r0, #65280
    orr     r0, r0, #16711680
    orr     r0, r0, #2130706432
    mov     r1, #0
    orr     r1, r1, #16711680
    orr     r1, r1, #4278190080
    muls    r2, r0, r1
    RECF
    mov     r0, #255
    orr     r0, r0, #65280
    orr     r0, r0, #16711680
    orr     r0, r0, #2130706432
    mov     r1, #120
    orr     r1, r1, #22016
    orr     r1, r1, #3407872
    orr     r1, r1, #301989888
    muls    r2, r0, r1
    RECF
    mov     r0, #0
    orr     r0, r0, #2147483648
    mov     r1, #0
    muls    r2, r0, r1
    RECF
    mov     r0, #0
    orr     r0, r0, #2147483648
    mov     r1, #1
    muls    r2, r0, r1
    RECF
    mov     r0, #0
    orr     r0, r0, #2147483648
    mov     r1, #255
    orr     r1, r1, #65280
    orr     r1, r1, #16711680
    orr     r1, r1, #2130706432
    muls    r2, r0, r1
    RECF
    mov     r0, #0
    orr     r0, r0, #2147483648
    mov     r1, #0
    orr     r1, r1, #2147483648
    muls    r2, r0, r1
    RECF
    mov     r0, #0
    orr     r0, r0, #2147483648
    mov     r1, #255
    orr     r1, r1, #65280
    orr     r1, r1, #16711680
    orr     r1, r1, #4278190080
    muls    r2, r0, r1
    RECF
    mov     r0, #0
    orr     r0, r0, #2147483648
    mov     r1, #255
    orr     r1, r1, #65280
    muls    r2, r0, r1
    RECF
    mov     r0, #0
    orr     r0, r0, #2147483648
    mov     r1, #0
    orr     r1, r1, #16711680
    orr     r1, r1, #4278190080
    muls    r2, r0, r1
    RECF
    mov     r0, #0
    orr     r0, r0, #2147483648
    mov     r1, #120
    orr     r1, r1, #22016
    orr     r1, r1, #3407872
    orr     r1, r1, #301989888
    muls    r2, r0, r1
    RECF
    mov     r0, #255
    orr     r0, r0, #65280
    orr     r0, r0, #16711680
    orr     r0, r0, #4278190080
    mov     r1, #0
    muls    r2, r0, r1
    RECF
    mov     r0, #255
    orr     r0, r0, #65280
    orr     r0, r0, #16711680
    orr     r0, r0, #4278190080
    mov     r1, #1
    muls    r2, r0, r1
    RECF
    mov     r0, #255
    orr     r0, r0, #65280
    orr     r0, r0, #16711680
    orr     r0, r0, #4278190080
    mov     r1, #255
    orr     r1, r1, #65280
    orr     r1, r1, #16711680
    orr     r1, r1, #2130706432
    muls    r2, r0, r1
    RECF
    mov     r0, #255
    orr     r0, r0, #65280
    orr     r0, r0, #16711680
    orr     r0, r0, #4278190080
    mov     r1, #0
    orr     r1, r1, #2147483648
    muls    r2, r0, r1
    RECF
    mov     r0, #255
    orr     r0, r0, #65280
    orr     r0, r0, #16711680
    orr     r0, r0, #4278190080
    mov     r1, #255
    orr     r1, r1, #65280
    orr     r1, r1, #16711680
    orr     r1, r1, #4278190080
    muls    r2, r0, r1
    RECF
    mov     r0, #255
    orr     r0, r0, #65280
    orr     r0, r0, #16711680
    orr     r0, r0, #4278190080
    mov     r1, #255
    orr     r1, r1, #65280
    muls    r2, r0, r1
    RECF
    mov     r0, #255
    orr     r0, r0, #65280
    orr     r0, r0, #16711680
    orr     r0, r0, #4278190080
    mov     r1, #0
    orr     r1, r1, #16711680
    orr     r1, r1, #4278190080
    muls    r2, r0, r1
    RECF
    mov     r0, #255
    orr     r0, r0, #65280
    orr     r0, r0, #16711680
    orr     r0, r0, #4278190080
    mov     r1, #120
    orr     r1, r1, #22016
    orr     r1, r1, #3407872
    orr     r1, r1, #301989888
    muls    r2, r0, r1
    RECF
    mov     r0, #255
    orr     r0, r0, #65280
    mov     r1, #0
    muls    r2, r0, r1
    RECF
    mov     r0, #255
    orr     r0, r0, #65280
    mov     r1, #1
    muls    r2, r0, r1
    RECF
    mov     r0, #255
    orr     r0, r0, #65280
    mov     r1, #255
    orr     r1, r1, #65280
    orr     r1, r1, #16711680
    orr     r1, r1, #2130706432
    muls    r2, r0, r1
    RECF
    mov     r0, #255
    orr     r0, r0, #65280
    mov     r1, #0
    orr     r1, r1, #2147483648
    muls    r2, r0, r1
    RECF
    mov     r0, #255
    orr     r0, r0, #65280
    mov     r1, #255
    orr     r1, r1, #65280
    orr     r1, r1, #16711680
    orr     r1, r1, #4278190080
    muls    r2, r0, r1
    RECF
    mov     r0, #255
    orr     r0, r0, #65280
    mov     r1, #255
    orr     r1, r1, #65280
    muls    r2, r0, r1
    RECF
    mov     r0, #255
    orr     r0, r0, #65280
    mov     r1, #0
    orr     r1, r1, #16711680
    orr     r1, r1, #4278190080
    muls    r2, r0, r1
    RECF
    mov     r0, #255
    orr     r0, r0, #65280
    mov     r1, #120
    orr     r1, r1, #22016
    orr     r1, r1, #3407872
    orr     r1, r1, #301989888
    muls    r2, r0, r1
    RECF
    mov     r0, #0
    orr     r0, r0, #16711680
    orr     r0, r0, #4278190080
    mov     r1, #0
    muls    r2, r0, r1
    RECF
    mov     r0, #0
    orr     r0, r0, #16711680
    orr     r0, r0, #4278190080
    mov     r1, #1
    muls    r2, r0, r1
    RECF
    mov     r0, #0
    orr     r0, r0, #16711680
    orr     r0, r0, #4278190080
    mov     r1, #255
    orr     r1, r1, #65280
    orr     r1, r1, #16711680
    orr     r1, r1, #2130706432
    muls    r2, r0, r1
    RECF
    mov     r0, #0
    orr     r0, r0, #16711680
    orr     r0, r0, #4278190080
    mov     r1, #0
    orr     r1, r1, #2147483648
    muls    r2, r0, r1
    RECF
    mov     r0, #0
    orr     r0, r0, #16711680
    orr     r0, r0, #4278190080
    mov     r1, #255
    orr     r1, r1, #65280
    orr     r1, r1, #16711680
    orr     r1, r1, #4278190080
    muls    r2, r0, r1
    RECF
    mov     r0, #0
    orr     r0, r0, #16711680
    orr     r0, r0, #4278190080
    mov     r1, #255
    orr     r1, r1, #65280
    muls    r2, r0, r1
    RECF
    mov     r0, #0
    orr     r0, r0, #16711680
    orr     r0, r0, #4278190080
    mov     r1, #0
    orr     r1, r1, #16711680
    orr     r1, r1, #4278190080
    muls    r2, r0, r1
    RECF
    mov     r0, #0
    orr     r0, r0, #16711680
    orr     r0, r0, #4278190080
    mov     r1, #120
    orr     r1, r1, #22016
    orr     r1, r1, #3407872
    orr     r1, r1, #301989888
    muls    r2, r0, r1
    RECF
    mov     r0, #120
    orr     r0, r0, #22016
    orr     r0, r0, #3407872
    orr     r0, r0, #301989888
    mov     r1, #0
    muls    r2, r0, r1
    RECF
    mov     r0, #120
    orr     r0, r0, #22016
    orr     r0, r0, #3407872
    orr     r0, r0, #301989888
    mov     r1, #1
    muls    r2, r0, r1
    RECF
    mov     r0, #120
    orr     r0, r0, #22016
    orr     r0, r0, #3407872
    orr     r0, r0, #301989888
    mov     r1, #255
    orr     r1, r1, #65280
    orr     r1, r1, #16711680
    orr     r1, r1, #2130706432
    muls    r2, r0, r1
    RECF
    mov     r0, #120
    orr     r0, r0, #22016
    orr     r0, r0, #3407872
    orr     r0, r0, #301989888
    mov     r1, #0
    orr     r1, r1, #2147483648
    muls    r2, r0, r1
    RECF
    mov     r0, #120
    orr     r0, r0, #22016
    orr     r0, r0, #3407872
    orr     r0, r0, #301989888
    mov     r1, #255
    orr     r1, r1, #65280
    orr     r1, r1, #16711680
    orr     r1, r1, #4278190080
    muls    r2, r0, r1
    RECF
    mov     r0, #120
    orr     r0, r0, #22016
    orr     r0, r0, #3407872
    orr     r0, r0, #301989888
    mov     r1, #255
    orr     r1, r1, #65280
    muls    r2, r0, r1
    RECF
    mov     r0, #120
    orr     r0, r0, #22016
    orr     r0, r0, #3407872
    orr     r0, r0, #301989888
    mov     r1, #0
    orr     r1, r1, #16711680
    orr     r1, r1, #4278190080
    muls    r2, r0, r1
    RECF
    mov     r0, #120
    orr     r0, r0, #22016
    orr     r0, r0, #3407872
    orr     r0, r0, #301989888
    mov     r1, #120
    orr     r1, r1, #22016
    orr     r1, r1, #3407872
    orr     r1, r1, #301989888
    muls    r2, r0, r1
    RECF
    mov     r0, #239
    orr     r0, r0, #48640
    orr     r0, r0, #11337728
    orr     r0, r0, #3724541952
    mov     r1, #0
    muls    r2, r0, r1
    RECF
    mov     r0, #239
    orr     r0, r0, #48640
    orr     r0, r0, #11337728
    orr     r0, r0, #3724541952
    mov     r1, #1
    muls    r2, r0, r1
    RECF
    mov     r0, #239
    orr     r0, r0, #48640
    orr     r0, r0, #11337728
    orr     r0, r0, #3724541952
    mov     r1, #255
    orr     r1, r1, #65280
    orr     r1, r1, #16711680
    orr     r1, r1, #2130706432
    muls    r2, r0, r1
    RECF
    mov     r0, #239
    orr     r0, r0, #48640
    orr     r0, r0, #11337728
    orr     r0, r0, #3724541952
    mov     r1, #0
    orr     r1, r1, #2147483648
    muls    r2, r0, r1
    RECF
    mov     r0, #239
    orr     r0, r0, #48640
    orr     r0, r0, #11337728
    orr     r0, r0, #3724541952
    mov     r1, #255
    orr     r1, r1, #65280
    orr     r1, r1, #16711680
    orr     r1, r1, #4278190080
    muls    r2, r0, r1
    RECF
    mov     r0, #239
    orr     r0, r0, #48640
    orr     r0, r0, #11337728
    orr     r0, r0, #3724541952
    mov     r1, #255
    orr     r1, r1, #65280
    muls    r2, r0, r1
    RECF
    mov     r0, #239
    orr     r0, r0, #48640
    orr     r0, r0, #11337728
    orr     r0, r0, #3724541952
    mov     r1, #0
    orr     r1, r1, #16711680
    orr     r1, r1, #4278190080
    muls    r2, r0, r1
    RECF
    mov     r0, #239
    orr     r0, r0, #48640
    orr     r0, r0, #11337728
    orr     r0, r0, #3724541952
    mov     r1, #120
    orr     r1, r1, #22016
    orr     r1, r1, #3407872
    orr     r1, r1, #301989888
    muls    r2, r0, r1
    RECF
    mov     r0, #1
    orr     r0, r0, #2147483648
    mov     r1, #0
    muls    r2, r0, r1
    RECF
    mov     r0, #1
    orr     r0, r0, #2147483648
    mov     r1, #1
    muls    r2, r0, r1
    RECF
    mov     r0, #1
    orr     r0, r0, #2147483648
    mov     r1, #255
    orr     r1, r1, #65280
    orr     r1, r1, #16711680
    orr     r1, r1, #2130706432
    muls    r2, r0, r1
    RECF
    mov     r0, #1
    orr     r0, r0, #2147483648
    mov     r1, #0
    orr     r1, r1, #2147483648
    muls    r2, r0, r1
    RECF
    mov     r0, #1
    orr     r0, r0, #2147483648
    mov     r1, #255
    orr     r1, r1, #65280
    orr     r1, r1, #16711680
    orr     r1, r1, #4278190080
    muls    r2, r0, r1
    RECF
    mov     r0, #1
    orr     r0, r0, #2147483648
    mov     r1, #255
    orr     r1, r1, #65280
    muls    r2, r0, r1
    RECF
    mov     r0, #1
    orr     r0, r0, #2147483648
    mov     r1, #0
    orr     r1, r1, #16711680
    orr     r1, r1, #4278190080
    muls    r2, r0, r1
    RECF
    mov     r0, #1
    orr     r0, r0, #2147483648
    mov     r1, #120
    orr     r1, r1, #22016
    orr     r1, r1, #3407872
    orr     r1, r1, #301989888
    muls    r2, r0, r1
    RECF
    mov     r0, #254
    orr     r0, r0, #65280
    orr     r0, r0, #16711680
    orr     r0, r0, #2130706432
    mov     r1, #0
    muls    r2, r0, r1
    RECF
    mov     r0, #254
    orr     r0, r0, #65280
    orr     r0, r0, #16711680
    orr     r0, r0, #2130706432
    mov     r1, #1
    muls    r2, r0, r1
    RECF
    mov     r0, #254
    orr     r0, r0, #65280
    orr     r0, r0, #16711680
    orr     r0, r0, #2130706432
    mov     r1, #255
    orr     r1, r1, #65280
    orr     r1, r1, #16711680
    orr     r1, r1, #2130706432
    muls    r2, r0, r1
    RECF
    mov     r0, #254
    orr     r0, r0, #65280
    orr     r0, r0, #16711680
    orr     r0, r0, #2130706432
    mov     r1, #0
    orr     r1, r1, #2147483648
    muls    r2, r0, r1
    RECF
    mov     r0, #254
    orr     r0, r0, #65280
    orr     r0, r0, #16711680
    orr     r0, r0, #2130706432
    mov     r1, #255
    orr     r1, r1, #65280
    orr     r1, r1, #16711680
    orr     r1, r1, #4278190080
    muls    r2, r0, r1
    RECF
    mov     r0, #254
    orr     r0, r0, #65280
    orr     r0, r0, #16711680
    orr     r0, r0, #2130706432
    mov     r1, #255
    orr     r1, r1, #65280
    muls    r2, r0, r1
    RECF
    mov     r0, #254
    orr     r0, r0, #65280
    orr     r0, r0, #16711680
    orr     r0, r0, #2130706432
    mov     r1, #0
    orr     r1, r1, #16711680
    orr     r1, r1, #4278190080
    muls    r2, r0, r1
    RECF
    mov     r0, #254
    orr     r0, r0, #65280
    orr     r0, r0, #16711680
    orr     r0, r0, #2130706432
    mov     r1, #120
    orr     r1, r1, #22016
    orr     r1, r1, #3407872
    orr     r1, r1, #301989888
    muls    r2, r0, r1
    RECF
    mov     r0, #15
    mov     r1, #0
    muls    r2, r0, r1
    RECF
    mov     r0, #15
    mov     r1, #1
    muls    r2, r0, r1
    RECF
    mov     r0, #15
    mov     r1, #255
    orr     r1, r1, #65280
    orr     r1, r1, #16711680
    orr     r1, r1, #2130706432
    muls    r2, r0, r1
    RECF
    mov     r0, #15
    mov     r1, #0
    orr     r1, r1, #2147483648
    muls    r2, r0, r1
    RECF
    mov     r0, #15
    mov     r1, #255
    orr     r1, r1, #65280
    orr     r1, r1, #16711680
    orr     r1, r1, #4278190080
    muls    r2, r0, r1
    RECF
    mov     r0, #15
    mov     r1, #255
    orr     r1, r1, #65280
    muls    r2, r0, r1
    RECF
    mov     r0, #15
    mov     r1, #0
    orr     r1, r1, #16711680
    orr     r1, r1, #4278190080
    muls    r2, r0, r1
    RECF
    mov     r0, #15
    mov     r1, #120
    orr     r1, r1, #22016
    orr     r1, r1, #3407872
    orr     r1, r1, #301989888
    muls    r2, r0, r1
    RECF
    mov     r0, #240
    orr     r0, r0, #61440
    orr     r0, r0, #15728640
    orr     r0, r0, #4026531840
    mov     r1, #0
    muls    r2, r0, r1
    RECF
    mov     r0, #240
    orr     r0, r0, #61440
    orr     r0, r0, #15728640
    orr     r0, r0, #4026531840
    mov     r1, #1
    muls    r2, r0, r1
    RECF
    mov     r0, #240
    orr     r0, r0, #61440
    orr     r0, r0, #15728640
    orr     r0, r0, #4026531840
    mov     r1, #255
    orr     r1, r1, #65280
    orr     r1, r1, #16711680
    orr     r1, r1, #2130706432
    muls    r2, r0, r1
    RECF
    mov     r0, #240
    orr     r0, r0, #61440
    orr     r0, r0, #15728640
    orr     r0, r0, #4026531840
    mov     r1, #0
    orr     r1, r1, #2147483648
    muls    r2, r0, r1
    RECF
    mov     r0, #240
    orr     r0, r0, #61440
    orr     r0, r0, #15728640
    orr     r0, r0, #4026531840
    mov     r1, #255
    orr     r1, r1, #65280
    orr     r1, r1, #16711680
    orr     r1, r1, #4278190080
    muls    r2, r0, r1
    RECF
    mov     r0, #240
    orr     r0, r0, #61440
    orr     r0, r0, #15728640
    orr     r0, r0, #4026531840
    mov     r1, #255
    orr     r1, r1, #65280
    muls    r2, r0, r1
    RECF
    mov     r0, #240
    orr     r0, r0, #61440
    orr     r0, r0, #15728640
    orr     r0, r0, #4026531840
    mov     r1, #0
    orr     r1, r1, #16711680
    orr     r1, r1, #4278190080
    muls    r2, r0, r1
    RECF
    mov     r0, #240
    orr     r0, r0, #61440
    orr     r0, r0, #15728640
    orr     r0, r0, #4026531840
    mov     r1, #120
    orr     r1, r1, #22016
    orr     r1, r1, #3407872
    orr     r1, r1, #301989888
    muls    r2, r0, r1
    RECF
    mov     r0, #85
    orr     r0, r0, #21760
    orr     r0, r0, #5570560
    orr     r0, r0, #1426063360
    mov     r1, #0
    muls    r2, r0, r1
    RECF
    mov     r0, #85
    orr     r0, r0, #21760
    orr     r0, r0, #5570560
    orr     r0, r0, #1426063360
    mov     r1, #1
    muls    r2, r0, r1
    RECF
    mov     r0, #85
    orr     r0, r0, #21760
    orr     r0, r0, #5570560
    orr     r0, r0, #1426063360
    mov     r1, #255
    orr     r1, r1, #65280
    orr     r1, r1, #16711680
    orr     r1, r1, #2130706432
    muls    r2, r0, r1
    RECF
    mov     r0, #85
    orr     r0, r0, #21760
    orr     r0, r0, #5570560
    orr     r0, r0, #1426063360
    mov     r1, #0
    orr     r1, r1, #2147483648
    muls    r2, r0, r1
    RECF
    mov     r0, #85
    orr     r0, r0, #21760
    orr     r0, r0, #5570560
    orr     r0, r0, #1426063360
    mov     r1, #255
    orr     r1, r1, #65280
    orr     r1, r1, #16711680
    orr     r1, r1, #4278190080
    muls    r2, r0, r1
    RECF
    mov     r0, #85
    orr     r0, r0, #21760
    orr     r0, r0, #5570560
    orr     r0, r0, #1426063360
    mov     r1, #255
    orr     r1, r1, #65280
    muls    r2, r0, r1
    RECF
    mov     r0, #85
    orr     r0, r0, #21760
    orr     r0, r0, #5570560
    orr     r0, r0, #1426063360
    mov     r1, #0
    orr     r1, r1, #16711680
    orr     r1, r1, #4278190080
    muls    r2, r0, r1
    RECF
    mov     r0, #85
    orr     r0, r0, #21760
    orr     r0, r0, #5570560
    orr     r0, r0, #1426063360
    mov     r1, #120
    orr     r1, r1, #22016
    orr     r1, r1, #3407872
    orr     r1, r1, #301989888
    muls    r2, r0, r1
    RECF
    mov     r0, #170
    orr     r0, r0, #43520
    orr     r0, r0, #11141120
    orr     r0, r0, #2852126720
    mov     r1, #0
    muls    r2, r0, r1
    RECF
    mov     r0, #170
    orr     r0, r0, #43520
    orr     r0, r0, #11141120
    orr     r0, r0, #2852126720
    mov     r1, #1
    muls    r2, r0, r1
    RECF
    mov     r0, #170
    orr     r0, r0, #43520
    orr     r0, r0, #11141120
    orr     r0, r0, #2852126720
    mov     r1, #255
    orr     r1, r1, #65280
    orr     r1, r1, #16711680
    orr     r1, r1, #2130706432
    muls    r2, r0, r1
    RECF
    mov     r0, #170
    orr     r0, r0, #43520
    orr     r0, r0, #11141120
    orr     r0, r0, #2852126720
    mov     r1, #0
    orr     r1, r1, #2147483648
    muls    r2, r0, r1
    RECF
    mov     r0, #170
    orr     r0, r0, #43520
    orr     r0, r0, #11141120
    orr     r0, r0, #2852126720
    mov     r1, #255
    orr     r1, r1, #65280
    orr     r1, r1, #16711680
    orr     r1, r1, #4278190080
    muls    r2, r0, r1
    RECF
    mov     r0, #170
    orr     r0, r0, #43520
    orr     r0, r0, #11141120
    orr     r0, r0, #2852126720
    mov     r1, #255
    orr     r1, r1, #65280
    muls    r2, r0, r1
    RECF
    mov     r0, #170
    orr     r0, r0, #43520
    orr     r0, r0, #11141120
    orr     r0, r0, #2852126720
    mov     r1, #0
    orr     r1, r1, #16711680
    orr     r1, r1, #4278190080
    muls    r2, r0, r1
    RECF
    mov     r0, #170
    orr     r0, r0, #43520
    orr     r0, r0, #11141120
    orr     r0, r0, #2852126720
    mov     r1, #120
    orr     r1, r1, #22016
    orr     r1, r1, #3407872
    orr     r1, r1, #301989888
    muls    r2, r0, r1
    RECF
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
