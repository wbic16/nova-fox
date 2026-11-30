#!/bin/bash
cd /home/wbic16/nf-repo/builds/demo24 || exit 1
sed -n '6845,6880p' game3.js | grep -n 'banter' 
awk 'NR>=6845 && NR<=7120 && /banter/' game3.js | head -5
grep -n 'banter-line' page3.html game3.js | head -4
