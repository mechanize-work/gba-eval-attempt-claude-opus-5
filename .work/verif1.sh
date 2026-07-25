#!/bin/bash
cd /task
for m in 14 16; do .work/objbud.sh 20 0 0 0 0 3 0 0 $m; done
for m in 14 16; do .work/objbud.sh 60 3 0 0 0 0 100 0 $m; done
for m in 14 16; do .work/objbud.sh 60 3 0 0 0 0 0 1 $m; done
for m in 10 12; do .work/objbud.sh 20 0 1 0 0 3 0 0 $m; done
for x in 0 240 250 464 480; do .work/objbud.sh 40 3 0 $x 0; done
