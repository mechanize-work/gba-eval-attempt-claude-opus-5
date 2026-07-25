#!/bin/bash
cd /task
for x in 256 257 258 449 450 455 448; do .work/objbud.sh 40 3 0 $x 0; done
for x in 0 239 240 248 255 256 257 258 264 272 479 480 481 490 496 511; do .work/objbud.sh 45 2 0 $x 0; done
