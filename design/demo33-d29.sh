#!/bin/bash
cd ~/nf-repo
git show 47a60e6:builds/demo29/game3.js > /tmp/d29-game3.js
wc -c /tmp/d29-game3.js
grep -n 'tunnel\|pocket\|transit\|kaleido\|cylinder\|passage\|corridor\|512' /tmp/d29-game3.js | head -60
