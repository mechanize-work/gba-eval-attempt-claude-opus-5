#!/bin/bash
# audev.sh "<writes>" -- list level-change events in both emulators
cd /task
T=/task/.work/tmp/ev$$
rm -rf $T; mkdir -p $T
python3 probe/genaud.py "$1" || exit 1
cp probe/aud_cfg.s $T/cfg.s
(cd $T && /task/probe/build.sh cfg.s 2>&1|grep -i error)
oracle run $T/cfg.gba ${2:-60} --dump-audio $T/o.wav >/dev/null 2>&1
/task/target/release/harness $T/cfg.gba ${2:-60} --dump-audio $T/m.wav >/dev/null
T=$T python3 - <<'PY'
import os,wave,array
T=os.environ['T']
def load(p):
    w=wave.open(p); d=w.readframes(w.getnframes()); a=array.array('h'); a.frombytes(d); return a[0::2]
o=load(T+'/o.wav'); m=load(T+'/m.wav')
def ev(a,thr=60):
    return [(i,a[i]-a[i-1]) for i in range(1,len(a)) if abs(a[i]-a[i-1])>thr]
eo=ev(o); em=ev(m)
print('%d oracle events, %d mine'%(len(eo),len(em)))
n=max(len(eo),len(em))
bad=0
for i in range(n):
    a=eo[i] if i<len(eo) else None
    b=em[i] if i<len(em) else None
    flag='' if a==b else 'X'
    if flag or os.environ.get('ALL'):
        if flag: bad+=1
        print('  %-16s %-16s %s'%(a,b,flag))
print('differing events:',bad)
PY
rm -rf $T
