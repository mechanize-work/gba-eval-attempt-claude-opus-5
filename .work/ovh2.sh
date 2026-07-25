#!/bin/bash
cd /task
for m in 13 14 15 16; do .work/objbud.sh 60 3 0 0 0 0 100 0 $m; done
for m in 13 14 16; do .work/objbud.sh 60 3 0 0 0 0 0 1 $m; done
