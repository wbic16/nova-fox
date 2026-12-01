#!/bin/bash
set -u
cd ~/nf-build-ee1679/builds/demo157
node test3.mjs > /tmp/b1679-unit.log 2>&1; echo "unit exit: $?"
tail -5 /tmp/b1679-unit.log
grep -c '^ok\|^PASS\|pass' /tmp/b1679-unit.log | head -1 || true
grep -i 'F-GAME-113' /tmp/b1679-unit.log | head -15
grep -iE 'fail|not ok' /tmp/b1679-unit.log | head -10 || echo "no fail lines"
