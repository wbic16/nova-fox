#!/bin/bash
cd /home/wbic16/nf-repo/builds/demo24 || exit 1
awk '/^<<<<<<</{n++; show=(n>=2)} show{print NR": "$0} /^>>>>>>>/{if(n>=2 && show)print "---END CONFLICT "n"---"; show=0}' page3.html | head -120
