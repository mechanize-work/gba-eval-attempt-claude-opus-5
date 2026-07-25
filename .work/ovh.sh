#!/bin/bash
cd /task
# 90 off-line normal fillers + M on-line 64-wide fillers
for m in 12 13 14 15 16; do .work/objbud.sh 90 3 0 0 0 0 100 0 $m; done
# 90 disabled fillers (affine=0,double=1) + M
for m in 12 13 15 16; do .work/objbud.sh 90 3 0 0 0 0 0 1 $m; done
