#!/bin/bash
cd /task
for hb in 0 1; do
for aff in 0 1; do
for sz in 0 1 2 3; do
for n in 3 20 45 46 47 60 90; do
.work/objbud.sh $n $sz $aff 0 $hb
done
done
done
done
# offscreen fillers
for x in 300 400 500; do
for n in 20 60 90; do
.work/objbud.sh $n 3 0 $x 0
done
done
