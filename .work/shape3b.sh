#!/bin/bash
cd /task
for m in 13 14 15 16; do .work/objbud.sh 20 0 0 0 0 3 0 0 $m; done
for m in 13 14 15 16; do .work/objbud.sh 20 3 0 0 0 3 0 0 $m; done
