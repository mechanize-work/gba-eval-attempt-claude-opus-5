#!/usr/bin/env python3
"""Generate a mid-scanline BG0VOFS write probe with a real 16-colour background.

Every row of every tile is a solid colour of its own (row r uses palette entry
r+1), so any change of the vertical scroll shows up immediately, whatever the
horizontal position.

usage: genraster4.py <ndelay> [value]
"""
import sys

n = int(sys.argv[1])
val = int(sys.argv[2], 0) if len(sys.argv) > 2 else 1
src = open('/task/probe/rasterw.s').read()
src = src.replace("""    mov     r2, #1
2:  subs    r2, r2, #1
    bne     2b""", '\n'.join(['    mov     r0, r0'] * n))

# 16-colour tiles: row r of every tile is solid colour r+1
old_tiles = src[src.index('    @ 8bpp tiles'):src.index('    mov     r0, #0x06000000\n    orr     r0, r0, #0x4000')]
new_tiles = """    @ 16-colour tiles: row r of every tile is solid colour r+1
    mov     r0, #0x06000000
    mov     r3, #0
2:  mov     r4, #0
3:  add     r6, r4, #1
    orr     r6, r6, r6, lsl #4
    orr     r6, r6, r6, lsl #8
    strh    r6, [r0], #2
    strh    r6, [r0], #2
    add     r4, r4, #1
    cmp     r4, #8
    blo     3b
    add     r3, r3, #1
    cmp     r3, #32
    blo     2b

"""
src = src.replace(old_tiles, new_tiles)
# 16 colours, no mosaic
src = src.replace("""    mov     r1, #0x40              @ mosaic
    orr     r1, r1, #0x0800        @ map base block 8
    orr     r1, r1, #0x80""", """    mov     r1, #0x0800            @ map base block 8""")
# the mid-line write and the vblank restore both target BG0VOFS
src = src.replace("""    mov     r1, #64
    strh    r1, [r12, #0x10]""",
                  '    mov     r1, #%d\n    strh    r1, [r12, #0x12]' % val)
src = src.replace("""    mov     r1, #0
    strh    r1, [r12, #0x10]""", '    mov     r1, #0\n    strh    r1, [r12, #0x12]')
open('/task/probe/raster4_cfg.s', 'w').write(src)
