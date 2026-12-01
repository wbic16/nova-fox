#!/bin/bash
set -u
cd ~/nf-build-ee1721/builds/demo165 || exit 1
rm -f /tmp/unit-t1723.exit
nohup bash -c 'cd ~/nf-build-ee1721/builds/demo165 && node test3.mjs > /tmp/unit-t1723.log 2>&1; echo $? > /tmp/unit-t1723.exit' >/dev/null 2>&1 &
echo "unit launched in background"
for i in $(seq 1 40); do [ -f /tmp/unit-t1723.exit ] && break; sleep 5; done
if [ -f /tmp/unit-t1723.exit ]; then echo "unit_exit=$(cat /tmp/unit-t1723.exit)"; else echo "unit still running after poll window"; exit 4; fi
tail -5 /tmp/unit-t1723.log
echo "--- summary grep ---"
grep -iE 'passed|failed' /tmp/unit-t1723.log | tail -5
echo "fgame120_ok_count: $(grep -c 'ok.*F-GAME-120:' /tmp/unit-t1723.log || true)"
grep "F-GAME-120:" /tmp/unit-t1723.log | head -25
