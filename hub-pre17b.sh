#!/bin/bash
cd /home/wbic16/nf-repo/builds || exit 1
grep -n 'id:' demo17/banter.js | head -12
grep -n 'JOY-\|banter-' demo17/banter.js | head -8
grep -c 'text:' demo17/banter.js
