#!/bin/bash
cd /task
T=/task/.work/tmp/nt$$
rm -rf $T; mkdir -p $T
python3 probe/genaud.py "0x24=0x80,0x22=2,0x20=0x8877,0x18=0xF000,nop=$1,0x1C=0x8080" || exit 1
cp probe/aud_cfg.s $T/cfg.s
(cd $T && /task/probe/build.sh cfg.s 2>&1|grep -i error)
oracle run $T/cfg.gba 45 --dump-audio $T/o.wav >/dev/null 2>&1
/task/target/release/harness $T/cfg.gba 45 --dump-audio $T/m.wav >/dev/null
T=$T python3 - "$1" <<'PY'
import os,sys,wave,array
T=os.environ['T']
def load(p):
    w=wave.open(p); d=w.readframes(w.getnframes()); a=array.array('h'); a.frombytes(d); return a[0::2]
o=load(T+'/o.wav'); m=load(T+'/m.wav')
def start(a):
    for i,v in enumerate(a):
        if abs(v)>1000: return i
print('nops=%-4s | oracle start %s | mine %s'%(sys.argv[1], start(o), start(m)))
PY
rm -rf $T
