#!/bin/bash
# vrchk.sh <args to vramtest.sh> -- print OK or the first differing sample
cd /task
out=$(.work/vramtest.sh "$@" 2>&1)
o=$(echo "$out"|sed -n 2p); m=$(echo "$out"|sed -n 3p)
if [ "${o#*oracle}" == "${m#*mine  }" ]; then echo "OK    $*"; else
  echo "DIFF  $*"; echo "   o:$(echo ${o#*oracle}|cut -c1-150)"; echo "   m:$(echo ${m#*mine}|cut -c1-150)"; fi
