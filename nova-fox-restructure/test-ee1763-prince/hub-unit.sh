#!/bin/bash
set -u
cd ~/nf-build-ee1761/builds/demo173 || exit 1
rm -f /tmp/unit-t1763.exit /tmp/unit-t1763.log
nohup bash -c 'cd ~/nf-build-ee1761/builds/demo173 && node test3.mjs > /tmp/unit-t1763.log 2>&1; echo $? > /tmp/unit-t1763.exit' >/dev/null 2>&1 &
echo "unit launched in background"
for i in $(seq 1 60); do [ -f /tmp/unit-t1763.exit ] && break; sleep 5; done
if [ -f /tmp/unit-t1763.exit ]; then echo "unit_exit=$(cat /tmp/unit-t1763.exit)"; else echo "unit still running after poll window"; exit 4; fi
wc -l /tmp/unit-t1763.log
tail -5 /tmp/unit-t1763.log
echo "--- summary grep ---"
grep -iE 'passed|failed' /tmp/unit-t1763.log | tail -5
echo "prince_ok_count: $(grep -c 'ok.*prince:' /tmp/unit-t1763.log || true)"
echo "prince_any_count: $(grep -c 'prince:' /tmp/unit-t1763.log || true)"
echo "prince_fail_count: $(grep 'prince:' /tmp/unit-t1763.log | grep -ci 'fail' || true)"
grep "prince:" /tmp/unit-t1763.log | head -40
echo "--- FAIL lines ---"
grep -i "FAIL" /tmp/unit-t1763.log | head -40 || echo "no FAIL lines"
