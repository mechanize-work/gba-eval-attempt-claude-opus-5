#!/bin/bash
# audtrig.sh <nops> [freqreg] -- when does the first PSG edge appear?
cd /task
T=/task/.work/tmp/tg$$
rm -rf $T; mkdir -p $T
python3 probe/genaud.py "0x24=0x80,0x22=2,0x20=0x1177,0=0,2=0xF080,nop=$1,4=${2:-0x8400}" || exit 1
cp probe/aud_cfg.s $T/cfg.s
(cd $T && /task/probe/build.sh cfg.s 2>&1|grep -i error)
oracle run $T/cfg.gba 45 --dump-audio $T/o.wav >/dev/null 2>&1
/task/target/release/harness $T/cfg.gba 45 --dump-audio $T/m.wav >/dev/null
T=$T python3 - "$1" "${2:-0x8400}" <<'PY'
import os,sys,wave,array
T=os.environ['T']
def load(p):
    w=wave.open(p); d=w.readframes(w.getnframes()); a=array.array('h'); a.frombytes(d); return a[0::2]
o=load(T+'/o.wav'); m=load(T+'/m.wav')
def start(a):
    for i,v in enumerate(a):
        if v!=0: return i
so,sm=start(o),start(m)
print('nops=%-4s freq=%s | oracle first edge %s | mine %s | delta %s'%(
    sys.argv[1],sys.argv[2],so,sm,(sm-so) if so and sm else '?'))
PY
rm -rf $T
