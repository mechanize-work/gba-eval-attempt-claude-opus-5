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
    path = '/task/probe/pp_%s.s' % name
    open(path, 'w').write(s)
    subprocess.run(['/task/probe/build.sh', 'pp_%s.s' % name], cwd='/task/probe',
                   check=True, capture_output=True)
    return '/task/probe/pp_%s.gba' % name


if __name__ == '__main__':
    names = sys.argv[1:] or list(FEATURES)
    for n in names:
        print(gen(n, FEATURES[n]))
