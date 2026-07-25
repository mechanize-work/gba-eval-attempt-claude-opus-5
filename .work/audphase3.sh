#!/bin/bash
# audphase3.sh <nops> -- when does a mixer-volume write take effect?
cd /task
T=/task/.work/tmp/p3$$
rm -rf $T; mkdir -p $T
base="0x24=0x80,0x22=2,0x20=0x1177,0=0,2=0xF080,4=0x8400"
python3 probe/genaud.py "$base,nop@1=$1,0x24@1=0x0000" || exit 1
cp probe/aud_cfg.s $T/a.s
python3 probe/genaud.py "$base,nop@1=$1" || exit 1
cp probe/aud_cfg.s $T/b.s
(cd $T && /task/probe/build.sh a.s >/dev/null 2>&1; /task/probe/build.sh b.s >/dev/null 2>&1)
for f in a b; do
  oracle run $T/$f.gba 45 --dump-audio $T/o$f.wav >/dev/null 2>&1
  /task/target/release/harness $T/$f.gba 45 --dump-audio $T/m$f.wav >/dev/null
done
T=$T python3 - "$1" <<'PY'
import os,sys,wave,array
T=os.environ['T']
def load(p):
    w=wave.open(p); d=w.readframes(w.getnframes()); a=array.array('h'); a.frombytes(d); return a[0::2]
oa=load(T+'/oa.wav'); ob=load(T+'/ob.wav')
ma=load(T+'/ma.wav'); mb=load(T+'/mb.wav')
def first(a,b):
    for i in range(min(len(a),len(b))):
        if a[i]!=b[i]: return i
    return None
print('nops=%-4s oracle effect at %s   mine at %s'%(sys.argv[1],first(oa,ob),first(ma,mb)))
PY
rm -rf $T
