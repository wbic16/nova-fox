#!/bin/bash
set -u
cd ~/nf-build-ee1721/builds/demo165
echo "== unit (pre-build) =="
node test3.mjs > /tmp/unit1.log 2>&1; echo "unit exit=$?"
tail -n 20 /tmp/unit1.log
grep -c "F-GAME-120" /tmp/unit1.log || true
grep "F-GAME-120" /tmp/unit1.log || true
grep -i "fail" /tmp/unit1.log | head -n 30 || true
