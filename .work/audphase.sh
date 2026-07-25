#!/bin/bash
# audphase.sh <delay-nops> -- report the sample index where the channel silences
cd /task
T=/task/.work/tmp/ph$$
rm -rf $T; mkdir -p $T
python3 probe/genaud.py "0x24=0x80,0x22=2,0x20=0x1177,0=0,2=0xF180,4=0x8400" "$1" || exit 1
cp probe/aud_cfg.s $T/cfg.s
(cd $T && /task/probe/build.sh cfg.s 2>&1 | grep -i error)
oracle run $T/cfg.gba 60 --dump-audio $T/o.wav >/dev/null 2>&1
/task/target/release/harness $T/cfg.gba 60 --dump-audio $T/m.wav >/dev/null
T=$T python3 - "$1" <<'PY'
import os,sys,wave,array
T=os.environ['T']
def load(p):
    w=wave.open(p); d=w.readframes(w.getnframes()); a=array.array('h'); a.frombytes(d); return a[0::2]
o=load(T+'/o.wav'); m=load(T+'/m.wav')
def last_edge(a):
    ed=[i for i in range(1,len(a)) if abs(a[i]-a[i-1])>80]
    return (ed[0], ed[-1]) if ed else (None,None)
so,lo=last_edge(o); sm,lm=last_edge(m)
print('delay=%3s | oracle start=%6s silence=%6s | mine start=%6s silence=%6s | dsil=%s'%(
    sys.argv[1],so,lo,sm,lm,(lm-lo) if (lo and lm) else '?'))
PY
rm -rf $T
