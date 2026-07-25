#!/bin/bash
cd /task
# shape 3 fillers at y=100 (not on line 0)
for m in 14 16; do .work/objbud.sh 20 0 0 0 0 3 100 0 $m; done
# affine shape 3
for m in 10 12 14; do .work/objbud.sh 20 0 1 0 0 3 0 0 $m; done
# shape 3 off-screen x
for m in 14 16; do .work/objbud.sh 20 0 0 300 0 3 0 0 $m; done
