#!/bin/bash
set -u
cd ~/nf-build-ee1747/builds/demo171 || exit 1
rm -f /tmp/unit-t1752.exit /tmp/unit-t1752.log
nohup bash -c 'cd ~/nf-build-ee1747/builds/demo171 && node test3.mjs > /tmp/unit-t1752.log 2>&1; echo $? > /tmp/unit-t1752.exit' >/dev/null 2>&1 &
echo "unit launched in background"
for i in $(seq 1 60); do [ -f /tmp/unit-t1752.exit ] && break; sleep 5; done
if [ -f /tmp/unit-t1752.exit ]; then echo "unit_exit=$(cat /tmp/unit-t1752.exit)"; else echo "unit still running after poll window"; exit 4; fi
wc -l /tmp/unit-t1752.log
tail -5 /tmp/unit-t1752.log
echo "--- summary grep ---"
grep -iE 'passed|failed' /tmp/unit-t1752.log | tail -5
echo "fgame114_ok_count: $(grep -c 'ok.*fgame114:' /tmp/unit-t1752.log || true)"
echo "fgame114_any_count: $(grep -c 'fgame114:' /tmp/unit-t1752.log || true)"
echo "fgame114_fail_count: $(grep 'fgame114:' /tmp/unit-t1752.log | grep -ci 'fail' || true)"
grep "fgame114:" /tmp/unit-t1752.log | head -40
echo "--- FAIL lines ---"
grep -i "FAIL" /tmp/unit-t1752.log | head -40 || echo "no FAIL lines"
