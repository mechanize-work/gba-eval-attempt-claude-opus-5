#!/bin/bash
# racetest.sh [period] [frames] -- when the sound DMA reads its buffer
cd /task
p=${1:-512}; n=${2:-30}
T=/task/.work/tmp/rc$$; rm -rf $T; mkdir -p $T
python3 probe/genrace.py $p ${3:-spin} || exit 1
cp probe/race_cfg.s $T/r.s
(cd $T && bash /task/probe/build.sh r.s 2>&1 | grep -i error)
oracle run $T/r.gba $n --dump-audio $T/o.wav >/dev/null 2>&1
./target/release/harness $T/r.gba $n --dump-audio $T/m.wav >/dev/null
T=$T P=$p python3 - <<'PY'
import os, wave, numpy as np
T=os.environ['T']
def rd(p):
    w=wave.open(p); return np.frombuffer(w.readframes(w.getnframes()),dtype='<i2').reshape(-1,2)[:,0]
a=rd(T+'/o.wav'); b=rd(T+'/m.wav')
n=min(len(a),len(b)); a=a[:n].astype(int); b=b[:n].astype(int)
eq=a==b
print('period=%-6s %d/%d samples exact (%.1f%%)' % (os.environ['P'], eq.sum(), n, 100*eq.mean()))
d=np.where(~eq)[0]
if len(d):
    i=d[0]
    print('  first diff at %d: oracle %s mine %s' % (i, a[i:i+6], b[i:i+6]))
PY
rm -rf $T
