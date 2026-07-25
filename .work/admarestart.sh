#!/bin/bash
# admarestart.sh <period> [reset_fifo]
cd /task
T=/task/.work/tmp/dr$$
rm -rf $T; mkdir -p $T
python3 probe/genadma2.py "$@" || exit 1
cp probe/adma2_cfg.s $T/cfg.s
(cd $T && /task/probe/build.sh cfg.s 2>&1|grep -i error)
oracle run $T/cfg.gba 60 --dump-audio $T/o.wav >/dev/null 2>&1
/task/target/release/harness $T/cfg.gba 60 --dump-audio $T/m.wav >/dev/null
T=$T python3 - "$@" <<'PY'
import os,sys,wave,array
T=os.environ['T']
def load(p):
    w=wave.open(p); d=w.readframes(w.getnframes()); a=array.array('h'); a.frombytes(d); return a[0::2]
o=load(T+'/o.wav'); m=load(T+'/m.wav')
n=min(len(o),len(m))
d=sum(1 for i in range(n) if o[i]!=m[i])
f=next((i for i in range(n) if o[i]!=m[i]), None)
print('period=%-6s reset=%-2s | differing %5d | first %s'%(sys.argv[1], sys.argv[2] if len(sys.argv)>2 else '0', d, f))
if f:
    print('  oracle', list(o[f-4:f+10]))
    print('  mine  ', list(m[f-4:f+10]))
PY
rm -rf $T
