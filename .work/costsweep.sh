#!/bin/bash
cd /task
for x in 0 100 176 200 232 236 239 240 241 242 245 250 252 254 255 256 260 270 300 350 400 448 470 480 496 500 511; do
  for n in 19 90; do
    .work/objbud.sh $n 3 0 $x 0
  done
done
