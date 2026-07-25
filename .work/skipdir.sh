#!/bin/bash
cd /task
# 60 small fillers ABOVE the marker line (y=100, 8x8) + 14 on-line 64-wide, markers at y=128
.work/objbud.sh 60 0 0 0 0 0 100 0 14 128
.work/objbud.sh 60 0 0 0 0 0 100 0 16 128
# fillers BELOW the marker line (y=200, 8x8)
.work/objbud.sh 60 0 0 0 0 0 200 0 14 128
.work/objbud.sh 60 0 0 0 0 0 200 0 16 128
