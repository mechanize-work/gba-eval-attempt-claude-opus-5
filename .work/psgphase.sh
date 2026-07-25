#!/bin/bash
# psgphase.sh <nops> <freqreg> -- pattern phase of a short-period square wave
cd /task
T=/task/.work/tmp/pp$$
rm -rf $T; mkdir -p $T
python3 probe/genaud.py "0x24=0x80,0x22=2,0x20=0x1177,0=0,2=0xF080,nop=$1,4=$2" || exit 1
cp probe/aud_cfg.s $T/cfg.s
(cd $T && /task/probe/build.sh cfg.s 2>&1|grep -i error)
oracle run $T/cfg.gba 45 --dump-audio $T/o.wav >/dev/null 2>&1
/task/target/release/harness $T/cfg.gba 45 --dump-audio $T/m.wav >/dev/null
T=$T python3 - "$1" "$2" <<'PY'
import os,sys,wave,array
T=os.environ['T']
def load(p):
    w=wave.open(p); d=w.readframes(w.getnframes()); a=array.array('h'); a.frombytes(d); return a[0::2]
o=load(T+'/o.wav'); m=load(T+'/m.wav')
def firsthigh(a):
    for i in range(20000, 20600):
        if a[i]>3000: return i
    return None
fo,fm=firsthigh(o),firsthigh(m)
print('nops=%-4s freq=%s | oracle first high %s | mine %s | delta %s'%(
    sys.argv[1],sys.argv[2],fo,fm,(fm-fo) if fo and fm else '?'))
PY
rm -rf $T
