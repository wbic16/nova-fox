#!/bin/bash
set -u
cd ~/nf-build-ee1773/builds/demo175 || exit 1
rm -f /tmp/unit-t1775.exit /tmp/unit-t1775.log
nohup bash -c 'cd ~/nf-build-ee1773/builds/demo175 && node test3.mjs > /tmp/unit-t1775.log 2>&1; echo $? > /tmp/unit-t1775.exit' >/dev/null 2>&1 &
echo "unit launched in background"
for i in $(seq 1 60); do [ -f /tmp/unit-t1775.exit ] && break; sleep 5; done
if [ -f /tmp/unit-t1775.exit ]; then echo "unit_exit=$(cat /tmp/unit-t1775.exit)"; else echo "unit still running after poll window"; exit 4; fi
wc -l /tmp/unit-t1775.log
tail -5 /tmp/unit-t1775.log
echo "--- summary grep ---"
grep -iE 'passed|failed' /tmp/unit-t1775.log | tail -5
echo "prince_ok_count: $(grep -c 'ok.*prince:' /tmp/unit-t1775.log || true)"
echo "prince_any_count: $(grep -c 'prince:' /tmp/unit-t1775.log || true)"
echo "prince_fail_count: $(grep 'prince:' /tmp/unit-t1775.log | grep -ci 'fail' || true)"
grep "prince:" /tmp/unit-t1775.log | head -60
echo "--- FAIL lines ---"
grep -i "FAIL" /tmp/unit-t1775.log | head -40 || echo "no FAIL lines"
