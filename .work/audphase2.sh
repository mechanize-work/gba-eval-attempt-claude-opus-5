#!/bin/bash
# audphase2.sh <nops> -- find the sample where a mixer-volume change lands
cd /task
T=/task/.work/tmp/p2$$
rm -rf $T; mkdir -p $T
python3 probe/genaud.py "0x24=0x80,0x22=2,0x20=0x1177,0=0,2=0xF080,4=0x8400,nop=$1,0x20=0x1144" || exit 1
cp probe/aud_cfg.s $T/cfg.s
(cd $T && /task/probe/build.sh cfg.s 2>&1|grep -i error)
oracle run $T/cfg.gba 45 --dump-audio $T/o.wav >/dev/null 2>&1
/task/target/release/harness $T/cfg.gba 45 --dump-audio $T/m.wav >/dev/null
T=$T python3 - "$1" <<'PY'
import os,sys,wave,array
T=os.environ['T']
def load(p):
    w=wave.open(p); d=w.readframes(w.getnframes()); a=array.array('h'); a.frombytes(d); return a[0::2]
o=load(T+'/o.wav'); m=load(T+'/m.wav')
def chg(a):
    # the amplitude drops when the master volume changes: find the first sample
    # whose |value| is well below the running peak
    peak=0; 
    for i,v in enumerate(a):
        if abs(v)>peak: peak=abs(v)
        if peak>3000 and abs(v)<peak*0.75 and abs(a[i-1])>peak*0.75 and v*a[i-1]>0:
            return i
    return None
print('nops=%-4s oracle change at %s   mine %s'%(sys.argv[1],chg(o),chg(m)))
PY
rm -rf $T
