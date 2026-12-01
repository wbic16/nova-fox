#!/bin/bash
cd /home/wbic16/nf-repo/builds/demo24 || exit 1
grep -n 'banterGoLive' game3.js
grep -n 'banterGoLive' game3.js | head -1 | cut -d: -f1 | xargs -I{} sh -c 'sed -n "$(({}-6)),$(({}+2))p" game3.js'
