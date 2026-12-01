#!/bin/bash
sed -n '6866,6892p' /home/wbic16/nf-repo/builds/demo24/game3.js
grep -n 'speedrun: {' -A8 /home/wbic16/nf-repo/builds/demo24/game3.js | head -12
