#!/bin/bash
cd /task
for m in 14 15 16; do .work/objbud.sh 60 3 0 300 0 0 0 0 $m; done
for m in 14 16; do .work/objbud.sh 60 3 0 448 0 0 0 0 $m; done
