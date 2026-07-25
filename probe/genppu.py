#!/usr/bin/env python3
"""Generate PPU sweep probe variants with selected features enabled."""
import subprocess
import sys

BASE = open('/task/probe/ppu1.s').read()

FEATURES = {
    # name: (dispcnt_and_mask, extra substitutions)
    'bgonly': dict(disp_and=0x0F07, blend=False, mosaic=False, win=False),
    'bg0': dict(disp_and=0x0107, blend=False, mosaic=False, win=False),
    'bg2aff': dict(disp_and=0x0407, blend=False, mosaic=False, win=False, mode=2),
    'objonly': dict(disp_and=0x1047, blend=False, mosaic=False, win=False),
    'bgwin': dict(disp_and=0xEF07, blend=False, mosaic=False, win=True),
    'bgblend': dict(disp_and=0x0F07, blend=True, mosaic=False, win=False),
    'bgmosaic': dict(disp_and=0x0F07, blend=False, mosaic=True, win=False),
    'all': dict(disp_and=0xFFFF, blend=True, mosaic=True, win=True),
    # valid-only object encodings (no prohibited shape 3 / mode 3)
    'objsafe': dict(disp_and=0x1047, blend=False, mosaic=False, win=False,
                    shape_mask=0x4000, mode_mask=0x0400),
    'objsafe2': dict(disp_and=0x1007, blend=False, mosaic=False, win=False,
                     shape_mask=0x8000, mode_mask=0x0800),
    'objblend': dict(disp_and=0x1047, blend=True, mosaic=False, win=False,
                     shape_mask=0x4000, mode_mask=0x0400),
    'objwin': dict(disp_and=0xF047, blend=True, mosaic=False, win=True,
                   shape_mask=0x4000, mode_mask=0x0800),
    'obj1d_s0m0': dict(disp_and=0x1047, blend=False, mosaic=False, win=False,
                       shape_mask=0x0000, mode_mask=0x0000),
    'obj2d_s0m0': dict(disp_and=0x1007, blend=False, mosaic=False, win=False,
                       shape_mask=0x0000, mode_mask=0x0000),
    'obj1d_s1m0': dict(disp_and=0x1047, blend=False, mosaic=False, win=False,
                       shape_mask=0x4000, mode_mask=0x0000),
    'obj1d_s0m1': dict(disp_and=0x1047, blend=False, mosaic=False, win=False,
                       shape_mask=0x0000, mode_mask=0x0400),
    'obj1d_s2m2': dict(disp_and=0x1047, blend=False, mosaic=False, win=False,
                      shape_mask=0x8000, mode_mask=0x0800),
    'obj2d_s1m1': dict(disp_and=0x1007, blend=False, mosaic=False, win=False,
                      shape_mask=0x4000, mode_mask=0x0400),
    'obj1d_s0m2': dict(disp_and=0x1047, blend=False, mosaic=False, win=False,
                      shape_mask=0x0000, mode_mask=0x0800),
    'obj1d_s2m0': dict(disp_and=0x1047, blend=False, mosaic=False, win=False,
                      shape_mask=0x8000, mode_mask=0x0000),
    'obj1d_s1m0': dict(disp_and=0x1047, blend=False, mosaic=False, win=False,
                      shape_mask=0x4000, mode_mask=0x0000),
    'obj1d_s0mm1': dict(disp_and=0x1047, blend=False, mosaic=False, win=False,
                      shape_mask=0x0000, mode_mask=0x0400),
    'obj1d_s3m0': dict(disp_and=0x1047, blend=False, mosaic=False, win=False,
                      shape_mask=0xC000, mode_mask=0x0000),
    'objmos': dict(disp_and=0x1047, blend=False, mosaic=True, win=False,
                   shape_mask=0x4000, mode_mask=0x0400),
}


def gen(name, cfg):
    s = BASE
    m = cfg['disp_and']
    lo = m & 0xFF
    hi = m & 0xFF00
    s = s.replace("    bic     r1, r1, #0x80          @ never forced blank",
                  "    bic     r1, r1, #0x80\n"
                  "    mov     r2, #%d\n    orr     r2, r2, #%d\n    and     r1, r1, r2" % (hi, lo))
    if 'mode' in cfg:
        s = s.replace("    and     r1, r9, #7\n    cmp     r1, #6\n    movhs   r1, #0",
                      "    mov     r1, #%d" % cfg['mode'])
    if not cfg['blend']:
        s = s.replace("    strh    r9, [r12, #0x50]      @ BLDCNT",
                      "    mov     r1, #0\n    strh    r1, [r12, #0x50]      @ BLDCNT")
    if not cfg['mosaic']:
        s = s.replace("    strh    r9, [r12, #0x4C]      @ MOSAIC",
                      "    mov     r1, #0\n    strh    r1, [r12, #0x4C]      @ MOSAIC")
    if not cfg['win']:
        for r in ('0x48', '0x4A'):
            s = s.replace("    strh    r9, [r12, #%s]" % r,
                          "    mov     r1, #0x3F\n    strh    r1, [r12, #%s]" % r)
    if 'shape_mask' in cfg:
        s = s.replace("    and     r7, r0, #0xC000        @ shape",
                      "    and     r7, r0, #%d        @ shape" % cfg['shape_mask'])
        s = s.replace("    and     r7, r7, #0x3F00        @ affine/dblsize/mode/mosaic/256col bits",
                      "    and     r7, r7, #%d\n    and     r8, r0, #0x3300\n    orr     r7, r7, r8" % cfg['mode_mask'])
    if 'setoam' in cfg:
        code = "    mov     r2, #0x07000000\n"
        for off, val in cfg['setoam']:
            code += "    mov     r6, #%d\n" % (val & 0xFF)
            if val & 0xFF00:
                code += "    orr     r6, r6, #%d\n" % (val & 0xFF00)
            code += "    mov     r7, #%d\n" % (off & 0xFF)
            if off & 0xFF00:
                code += "    orr     r7, r7, #%d\n" % (off & 0xFF00)
            code += "    strh    r6, [r2, r7]\n"
        s = s.replace("    mov     r10, #0                @ frame counter",
                      code + "    mov     r10, #0                @ frame counter")
    if 'setobj' in cfg:
        idx, a0, a1, a2 = cfg['setobj']
        code = ("    mov     r2, #0x07000000\n"
                "    add     r2, r2, #%d\n" % (idx * 8))
        for off, val in ((0, a0), (2, a1), (4, a2)):
            code += "    mov     r6, #%d\n" % (val & 0xFF)
            if val & 0xFF00:
                code += "    orr     r6, r6, #%d\n" % (val & 0xFF00)
            code += "    strh    r6, [r2, #%d]\n" % off
        s = s.replace("    mov     r10, #0                @ frame counter",
                      code + "    mov     r10, #0                @ frame counter")
    if 'nobj' in cfg:
        s = s.replace("    mov     r10, #0                @ frame counter",
                      "    mov     r2, #0x07000000\n"
                      "    mov     r5, #%d\n"
                      "h1: add     r3, r2, r5, lsl #3\n"
                      "    mov     r6, #0x200\n"
                      "    strh    r6, [r3]\n"
                      "    add     r5, r5, #1\n"
                      "    cmp     r5, #128\n"
                      "    blo     h1\n"
                      "    mov     r10, #0                @ frame counter" % cfg['nobj'])
    path = '/task/probe/pp_%s.s' % name
    open(path, 'w').write(s)
    subprocess.run(['/task/probe/build.sh', 'pp_%s.s' % name], cwd='/task/probe',
                   check=True, capture_output=True)
    return '/task/probe/pp_%s.gba' % name


if __name__ == '__main__':
    names = sys.argv[1:] or list(FEATURES)
    for n in names:
        print(gen(n, FEATURES[n]))
