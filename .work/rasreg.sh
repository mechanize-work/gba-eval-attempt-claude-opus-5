#!/bin/bash
# rasreg.sh <ndelay> <reg> <val> -- mid-line write of any PPU register, line 50
cd /task
T=/task/.work/tmp/rr$$; rm -rf $T; mkdir -p $T/o $T/m
python3 probe/genraster.py "$@" || exit 1
cp probe/raster_cfg.s $T/r.s
(cd $T && bash /task/probe/build.sh r.s >/dev/null 2>&1)
oracle run $T/r.gba 8 --dump-frames $T/o >/dev/null 2>&1
./target/release/harness $T/r.gba 8 --dump-frames $T/m >/dev/null
python3 - "$T" "$*" <<'PY'
import sys
T=sys.argv[1]; lbl=sys.argv[2]
def rd(p):
    x=open(p,'rb').read(); i=x.index(b'255\n')+4; return x[i:]
def row(P,y=50):
    # sample every 8 px: 'W' white, '.' matches line 49, 'x' otherwise
    out=''
    for x in range(0,240,8):
        a=P[(y*240+x)*3:(y*240+x)*3+3]; b=P[(49*240+x)*3:(49*240+x)*3+3]
        out += 'W' if a==b'\xff\xff\xff' else ('.' if a==b else 'x')
    return out
for f in (3,4,5):
    o=rd('%s/o/frame_%05d.ppm'%(T,f)); m=rd('%s/m/frame_%05d.ppm'%(T,f))
    print('%-12s f%d oracle %s' % (lbl, f, row(o)))
    print('%-12s    mine   %s' % ('', row(m)))
PY
rm -rf $T
