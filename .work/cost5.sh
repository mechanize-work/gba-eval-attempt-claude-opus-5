#!/bin/bash
cd /task
for n in 19 40 90; do
for x in 245 250 464 472 480 490; do .work/objbud.sh $n 3 0 $x 0; done
done
for x in 0 480 490 500; do .work/objbud.sh 12 3 1 $x 0; .work/objbud.sh 8 3 1 $x 0; done
for x in 240 248 255 256 481 496 511; do .work/objbud.sh 45 2 0 $x 0; done
