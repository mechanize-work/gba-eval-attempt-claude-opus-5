#!/bin/bash
cd /task
T=/task/.work/tmp/ds$$
rm -rf $T; mkdir -p $T
python3 probe/genadma.py "$1" "${2:-0}" || exit 1
cp probe/adma_cfg.s $T/cfg.s
(cd $T && /task/probe/build.sh cfg.s 2>&1|grep -i error)
oracle run $T/cfg.gba 45 --dump-audio $T/o.wav >/dev/null 2>&1
/task/target/release/harness $T/cfg.gba 45 --dump-audio $T/m.wav >/dev/null
T=$T python3 - "$1" "${2:-0}" <<'PY'
import os,sys,wave,array
T=os.environ['T']
def load(p):
    w=wave.open(p); d=w.readframes(w.getnframes()); a=array.array('h'); a.frombytes(d); return a[0::2]
o=load(T+'/o.wav'); m=load(T+'/m.wav')
def start(a):
    for i,v in enumerate(a):
        if v!=0: return i
    return None
so,sm=start(o),start(m)
n=min(len(o),len(m))
d=sum(1 for i in range(n) if o[i]!=m[i])
print('period=%-6s presc=%s | oracle start=%s mine start=%s (delta=%s) | differing=%d'%(
    sys.argv[1],sys.argv[2],so,sm,(sm-so) if so and sm else '?',d))
PY
rm -rf $T
