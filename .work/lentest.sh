#!/bin/bash
# lentest.sh <lengthload>
cd /task
T=/task/.work/tmp/ln$$
rm -rf $T; mkdir -p $T
V=$(printf '0x%X' $((0xF080 | $1)))
python3 probe/genaud.py "0x24=0x80,0x22=2,0x20=0x1177,0=0,2=$V,4=0xC400" || exit 1
cp probe/aud_cfg.s $T/cfg.s
(cd $T && /task/probe/build.sh cfg.s 2>&1|grep -i error)
oracle run $T/cfg.gba 60 --dump-audio $T/o.wav >/dev/null 2>&1
/task/target/release/harness $T/cfg.gba 60 --dump-audio $T/m.wav >/dev/null
T=$T python3 - "$1" <<'PY'
import os,sys,wave,array
T=os.environ['T']
def load(p):
    w=wave.open(p); d=w.readframes(w.getnframes()); a=array.array('h'); a.frombytes(d); return a[0::2]
o=load(T+'/o.wav'); m=load(T+'/m.wav')
def stop(a):
    # last sample with a large jump (an edge) = the last active edge
    last=None
    for i in range(1,len(a)):
        if abs(a[i]-a[i-1])>2000: last=i
    return last
so,sm=stop(o),stop(m)
print('len_load=%-3s ticks=%-3s | oracle last edge %s | mine %s | delta %s'%(
    sys.argv[1], 64-int(sys.argv[1]), so, sm, (sm-so) if so and sm else '?'))
PY
rm -rf $T
