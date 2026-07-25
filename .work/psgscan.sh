#!/bin/bash
# psgscan.sh <freq...> -- square-wave phase check at various frequencies
cd /task
for f in "$@"; do
  T=/task/.work/tmp/ps$$; rm -rf $T; mkdir -p $T
  x=$(python3 -c "print(hex(0x8000 | $f))")
  python3 probe/genaud.py "0x24=0x80,0x20=0x1177,0x22=2,2=0xF080,4=$x" || exit 1
  cp probe/aud_cfg.s $T/cfg.s
  (cd $T && /task/probe/build.sh cfg.s 2>&1 | grep -i error)
  oracle run $T/cfg.gba 60 --dump-audio $T/o.wav >/dev/null 2>&1
  ./target/release/harness $T/cfg.gba 60 --dump-audio $T/m.wav >/dev/null
  F=$f T=$T python3 - <<'PY'
import wave, array, numpy as np, os
def load(p):
    w=wave.open(p); a=array.array('h'); a.frombytes(w.readframes(w.getnframes())); return a
T=os.environ['T']
A=np.array(load(T+'/o.wav'),dtype=np.int32)[::2]; B=np.array(load(T+'/m.wav'),dtype=np.int32)[::2]
n=min(len(A),len(B))
best=(0,0)
for lag in range(-6,7):
    if lag>=0: x,y=A[lag:n],B[:n-lag]
    else: x,y=A[:n+lag],B[-lag:n]
    e=np.mean(x==y)
    if e>best[1]: best=(lag,e)
f=int(os.environ['F']); p=(2048-f)*16
print('freq=%-5d period=%-7d best lag %2d exact %.3f' % (f,p,best[0],best[1]))
PY
  rm -rf $T
done
